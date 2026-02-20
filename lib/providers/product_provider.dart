import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/product/product_list_response_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';
import 'package:mahaly/utils/logger.dart';
import 'package:collection/collection.dart';

class ProductProvider with ChangeNotifier {
  final String baseUrl = '/api/v1/products';
  List<ProductModel> products = [];
  List<ProductModel> filteredProducts = [];
  Map selectedFilters = <String, dynamic>{};
  bool isLoading = true;
  var sortByQuantityAsc = false;
  bool showZeroQuantity = false;
  bool showZeroCost = false;
  final searchController = TextEditingController();
  String? searchQuery;
  String sortField = '';
  bool sortAscending = true;
  Set<String> groups = <String>{};

  // Offline/online mode flag
  bool isOfflineMode = false;
  final OfflineService _offlineService = OfflineService();

  ProductProvider() {
    fetchProducts();
  }

  void searchProducts(String query) async {
    searchQuery = query;

    // Check if offline search should be used
    final isConnected = _offlineService.connectivityService.isConnected;
    final shouldUseOffline =
        OfflineFeatureHelper.shouldUseOffline('products') && !isConnected;

    if (shouldUseOffline) {
      await _searchProductsOffline(query);
    } else {
      filterProducts();
    }
  }

  Future<void> _searchProductsOffline(String query) async {
    // Only perform offline search if offline features are enabled
    if (!OfflineFeatureHelper.isModuleOfflineSupported('products')) {
      filterProducts();
      return;
    }

    isLoading = true;
    notifyListeners();
    try {
      final results = await _offlineService.databaseHelper
          .searchProductsOffline(query: query);
      products = results.map((e) => ProductModel.fromMap(e)).toList();
      filterProducts();
      OfflineFeatureHelper.logOfflineOperation('products', 'search_offline',
          'Found ${products.length} results for "$query"');
    } catch (e) {
      // Handle error
      products = [];
      filterProducts();
      OfflineFeatureHelper.logOfflineOperation(
          'products', 'search_offline_failed', e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void changeIsLoading() {
    notifyListeners();
  }

  /// Populate groups set from products
  void _populateGroups() {
    groups.clear();
    for (final product in products) {
      if (product.group != null && product.group!.isNotEmpty) {
        groups.add(product.group!);
      }
    }
  }

  num get productTotalAmount {
    return filteredProducts.fold(0, (prev, product) {
      return prev + product.quantity * (product.costPrice ?? 0);
    });
  }

  void filterProducts() {
    filteredProducts = products; // Start with all products

    // Apply attribute filters
    if (selectedFilters.isNotEmpty) {
      filteredProducts = products.where((product) {
        for (var entry in selectedFilters.entries) {
          final key = entry.key;
          dynamic value = entry.value;

          if (value == null) continue;

          if (value == '-') {
            value = null;
          }

          // Handle group filtering
          if (key == 'group') {
            if (value == 'all' || value == null) {
              continue; // Show all products
            } else if (value == 'no_group') {
              if (product.group != null && product.group!.isNotEmpty) {
                return false;
              }
            } else {
              if (product.group != value) {
                return false;
              }
            }
          } else if (product.attributes[key] != value) {
            return false;
          }
        }
        return true;
      }).toList();
    }

    // Apply zero quantity filter
    if (showZeroQuantity) {
      filteredProducts =
          filteredProducts.where((product) => product.quantity == 0).toList();
    }
    if (showZeroCost) {
      filteredProducts =
          filteredProducts.where((product) => product.costPrice == 0).toList();
    }

    // Apply search query filter (name or barcode)
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      // Split search query into words and filter out empty strings
      final searchWords = searchQuery!
          .toLowerCase()
          .split(' ')
          .where((word) => word.isNotEmpty)
          .toList();

      final nameFilteredProducts = filteredProducts.where((product) {
        final productName = product.name.toLowerCase();
        // Check if all search words exist in the product name
        return searchWords.every((word) => productName.contains(word));
      }).toList();

      final barcodeFilteredProducts =
          filterProductsByBarcode(filteredProducts, searchQuery);

      // Combine results (distinct)
      filteredProducts =
          (nameFilteredProducts + barcodeFilteredProducts).toSet().toList();
    }

    isLoading = false;
    notifyListeners();
  }

  ProductModel? getProductByBarcode(String barcode) {
    return products.firstWhereOrNull((product) =>
        product.barcodes != null && product.barcodes!.contains(barcode));
  }

  Future<void> fetchProducts({bool showLoading = true}) async {
    isLoading = true;
    notifyListeners();

    // Check if offline features are enabled and determine operation mode
    final isConnected = _offlineService.connectivityService.isConnected;
    final shouldUseOffline =
        OfflineFeatureHelper.shouldUseOffline('products') && !isConnected;

    if (shouldUseOffline) {
      // Offline mode: Load from local database
      await _loadProductsFromDatabase();
      if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
        Logger.offline('Products loaded from offline database');
      }
    } else {
      // Online mode: Fetch from API
      await _fetchProductsFromAPI();

      // Cache to database if offline features are enabled
      if (OfflineFeatureHelper.isModuleOfflineSupported('products')) {
        await _cacheProductsToDatabase();
      }
    }
  }

  /// Load products from local database
  Future<void> _loadProductsFromDatabase() async {
    try {
      final results = await _offlineService.databaseHelper.getAllProducts();
      products = results.map((e) => ProductModel.fromMap(e)).toList();
      _populateGroups();
      filterProducts();
    } catch (e) {
      products = [];
      filterProducts();
      OfflineFeatureHelper.logOfflineOperation(
          'products', 'load_from_db_failed', e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch products from API
  Future<void> _fetchProductsFromAPI() async {
    try {
      final response = await ApiClient.get(baseUrl);
      if (response.statusCode == 200) {
        final productResponse =
            ProductListResponseModel.fromJson(response.data);
        products = productResponse.products;
        _populateGroups();
        filterProducts();
        OptionsService().updateOptionsFromProducts(products);
      }
    } catch (e, s) {
      ApiClient.logError(e, s);

      // Fallback to offline if API fails and offline is supported
      if (OfflineFeatureHelper.isModuleOfflineSupported('products')) {
        try {
          await _loadProductsFromDatabase();
          // Show offline message instead of error
          if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
            Logger.warning(
                'API failed, falling back to offline data', 'product');
          }
        } catch (dbError) {
          OfflineFeatureHelper.logOfflineOperation(
              'products', 'fallback_failed', dbError.toString());
        }
      } else {
        // If offline not supported, show network error
        OfflineFeatureHelper.debugLog(
            'products', 'API failed and offline not supported: $e');
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Cache products to local database
  Future<void> _cacheProductsToDatabase() async {
    try {
      for (final product in products) {
        await _offlineService.databaseHelper
            .insertOrUpdateProduct(product.toMap());
      }
      OfflineFeatureHelper.logOfflineOperation(
          'products', 'cache_updated', '${products.length} products cached');
    } catch (e) {
      OfflineFeatureHelper.logOfflineOperation(
          'products', 'cache_failed', e.toString());
    }
  }

  Future<ProductModel> getProductById(dynamic productId) async {
    try {
      final response = await ApiClient.get('$baseUrl/$productId');
      if (response.statusCode == 200) {
        return ProductModel.fromJson(response.data['product']);
      } else {
        throw Exception("فشل في جلب المنتج");
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      throw Exception("فشل في جلب المنتج");
    }
  }

  Future<bool> saveProduct(dynamic productId, ProductModel product) async {
    try {
      late final Response response;
      if (productId == null) {
        response = await ApiClient.post(baseUrl, product.toJson());
      } else {
        response = await ApiClient.put('$baseUrl/$productId', product.toJson());
      }

      if (response.statusCode == 200) {
        fetchProducts();
        return true;
      } else {
        throw FailedResponseModel.fromJson(response.data);
      }
    } catch (e, s) {
      if (e is DioException) {
        throw FailedResponseModel.fromJson(e.response!.data);
      } else {
        ApiClient.logError(e, s);
        throw Exception("فشل في تحديث المنتج");
      }
    }
  }

  void sortProductsByQuantity() {
    if (sortByQuantityAsc) {
      filteredProducts.sort((a, b) => a.quantity.compareTo(b.quantity));
    } else {
      filteredProducts.sort((a, b) => b.quantity.compareTo(a.quantity));
    }
    sortByQuantityAsc = !sortByQuantityAsc;
    notifyListeners();
  }

  void clearSelectedFilters() {
    selectedFilters.clear();
    filterProducts();
  }

  /// Set group filter
  void setGroupFilter(String? group) {
    if (group == null || group == 'all') {
      selectedFilters.remove('group');
    } else {
      selectedFilters['group'] = group;
    }
    filterProducts();
  }

  /// Add new group to groups set
  void addGroup(String group) {
    if (group.isNotEmpty && !groups.contains(group)) {
      groups.add(group);
      notifyListeners();
    }
  }

  void deleteProduct(BuildContext? context, String id) async {
    // Added context
    try {
      final response = await ApiClient.delete('$baseUrl/$id');
      if (response.statusCode == 200) {
        fetchProducts();
      } else {
        if (context != null) {
          errorSnackBar(
              context, "فشل في حذف المنتج ${response.data['message']}");
        }
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      if (context != null) errorSnackBar(context, "فشل في حذف المنتج");
    }
  }

  void sortProducts(String field) {
    if (sortField == field) {
      sortAscending = !sortAscending;
    } else {
      sortField = field;
      sortAscending = true;
    }

    switch (sortField) {
      case 'name':
        filteredProducts.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'quantity':
        filteredProducts.sort((a, b) => a.quantity.compareTo(b.quantity));
        break;
      case 'costPrice':
        filteredProducts.sort((a, b) => a.costPrice!.compareTo(b.costPrice!));
        break;
      case 'salePrice':
        filteredProducts.sort((a, b) => a.salePrice.compareTo(b.salePrice));
        break;
      default:
        break;
    }

    if (!sortAscending) {
      filteredProducts = filteredProducts.reversed.toList();
    }

    notifyListeners();
  }
}

List<ProductModel> filterProductsByBarcode(
    List<ProductModel> products, String? searchQuery) {
  if (searchQuery == null || searchQuery.isEmpty) {
    return products;
  }

  return products.where((product) {
    if (product.barcodes != null && product.barcodes!.isNotEmpty) {
      return product.barcodes!.any((barcode) =>
          barcode.toLowerCase().contains(searchQuery.toLowerCase()));
    }
    return false;
  }).toList();
}
