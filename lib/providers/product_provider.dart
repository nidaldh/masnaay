import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/product/product_list_response_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ProductProvider with ChangeNotifier {
  final String baseUrl = '/api/v1/products';
  List<ProductModel> products = [];
  var filteredProducts = <ProductModel>[];
  Map selectedFilters = <String, dynamic>{};
  bool isLoading = true;
  var sortByQuantityAsc = false;
  bool showZeroQuantity = false;
  bool showZeroCost = false;
  final searchController = TextEditingController();
  String? searchQuery;
  String sortField = '';
  bool sortAscending = true;

  ProductProvider() {
    fetchProducts();
  }

  void searchProducts(String query) {
    searchQuery = query;
    filterProducts();
  }

  void changeIsLoading() {
    // isLoading = !isLoading;
    notifyListeners();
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

          if (product.attributes[key] != value) {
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

  // get product by barcode
  ProductModel? getProductByBarcode(String barcode) {
    return products.firstWhere(
      (product) => product.barcodes!.contains(barcode),
    );
  }

  void fetchProducts({bool showLoading = true}) async {
    if (showLoading) {
      changeIsLoading();
    }
    try {
      final response = await ApiClient.get(baseUrl);
      if (response.statusCode == 200) {
        final productResponse =
            ProductListResponseModel.fromJson(response.data);
        products = productResponse.products;
        filterProducts();
        OptionsService().updateOptionsFromProducts(products);
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    } finally {
      if (showLoading) {
        changeIsLoading();
      }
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
        response = await ApiClient.post(baseUrl, product.toMap());
      } else {
        response = await ApiClient.put('$baseUrl/$productId', product.toMap());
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

  void deleteProduct(BuildContext? context, String id) async {
    // Added context
    try {
      final response = await ApiClient.delete('$baseUrl/$id');
      if (response.statusCode == 200) {
        fetchProducts();
      } else {
        if (context != null)
          errorSnackBar(
              context, "فشل في حذف المنتج ${response.data['message']}");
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
