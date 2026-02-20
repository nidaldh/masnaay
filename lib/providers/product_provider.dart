import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/new_product_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/product/product_list_response_model.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ProductProvider with ChangeNotifier {
  final String baseUrl = '/api/v1/products';
  List<NewProductModel> products = [];
  var filteredProducts = <NewProductModel>[];
  Map selectedFilters = <String, dynamic>{};
  bool isLoading = true;
  var sortByQuantityAsc = false;

  final searchController = TextEditingController();
  String? searchQuery;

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

  num get assumedTotalSale {
    return filteredProducts.fold(0, (prev, product) {
      return prev + product.quantity * (product.costPrice ?? 0);
    });
  }

  void filterProducts() {
    // changeIsLoading();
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
    } else {
      filteredProducts = products;
    }
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      filteredProducts = filteredProducts.where((product) {
        return product.name.toLowerCase().contains(searchQuery!.toLowerCase());
      }).toList();
    }
    isLoading = false;
    notifyListeners();
  }

  void fetchProducts() async {
    changeIsLoading();

    try {
      final response = await ApiService().getRequest(baseUrl);
      if (response.statusCode == 200) {
        final productResponse =
            ProductListResponseModel.fromJson(response.data);
        products = productResponse.products;
        filterProducts();
        OptionsService().updateOptionsFromProducts(products);
      }
    } catch (e, s) {
      ApiService().logError(e, s);
    } finally {
      changeIsLoading();
    }
  }

  Future<NewProductModel> getProductById(dynamic productId) async {
    try {
      final response = await ApiService().getRequest('$baseUrl/$productId');
      if (response.statusCode == 200) {
        return NewProductModel.fromJson(response.data['product']);
      } else {
        throw Exception("فشل في جلب المنتج");
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      throw Exception("فشل في جلب المنتج");
    }
  }

  Future<bool> saveProduct(dynamic productId, NewProductModel product) async {
    try {
      late final Response response;
      if (productId == null) {
        response = await ApiService().postRequest(baseUrl, product.toMap());
      } else {
        response = await ApiService()
            .putRequest('$baseUrl/$productId', product.toMap());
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
        ApiService().logError(e, s);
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

  void deleteProduct(String id) async {
    try {
      final response = await ApiService().deleteRequest('$baseUrl/$id');
      if (response.statusCode == 200) {
        fetchProducts();
      } else {
        errorSnackBar("فشل في حذف المنتج ${response.data['message']}");
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      errorSnackBar("فشل في حذف المنتج");
    }
  }
}
