import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/models/product/car_wash_product_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/resto_product_model.dart';
import 'package:mahaly/models/product/retail_shop_product_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/product/product_list_response_model.dart';
import 'package:mahaly/models/product/tires_and_repairs_product_model.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/xlsx_util.dart';

class ProductController extends GetxController {
  var products = <ProductModel>[];
  var filteredProducts = <ProductModel>[].obs;
  num totalCost = 0;
  var isLoading = false.obs;

  var sortByNameAsc = false.obs;
  var sortByQuantityAsc = false.obs;
  var sortByLocationAsc = false.obs;
  List<String> locations = [];
  List<String> statuses = [];
  List<String> brands = [];

  String? selectedStatus;
  String? searchQuery;
  String? selectedLocation;
  bool filterZeroQuantity = false;

  get assumedTotalSale {
    return filteredProducts.fold(0.0, (prev, product) {
      if (product is RetailShopProductModel) {
        return prev + product.quantity * product.minPrice;
      }
      return prev + product.quantity * product.salePrice;
    });
  }

  @override
  void onInit() {
    super.onInit();
    _fetchProducts();
  }

  void _fetchProducts() async {
    isLoading.value = true;
    try {
      final response = await ApiService().getRequest('/api/products');
      if (response.statusCode == 200) {
        final productResponse =
            ProductListResponseModel.fromJson(response.data);
        products = productResponse.products;
        update(['products']);
        if (UserManager.store!.storeType == StoreType.tiresAndRepairs) {
          brands = products
              .whereType<TiresAndRepairsProductModel>()
              .map((product) => product.brandName)
              .toSet()
              .toList();
          statuses = products
              .whereType<TiresAndRepairsProductModel>()
              .map((product) => product.status.name)
              .toSet()
              .toList();
        } else if (UserManager.store!.storeType == StoreType.retailShop) {
          for (var product in products) {
            final location = (product as RetailShopProductModel).location;
            if (!locations.contains(location)) {
              locations.add(location ?? '');
            }
          }
        }
        filterProducts();
      } else {
        Get.snackbar("Fetch Products Failed", response.data['message']);
      }
    } catch (e, s) {
      ApiService().logError(e, s);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshProducts() async {
    searchQuery = null;
    selectedLocation = null;
    selectedStatus = null;
    update(['filters']);
    _fetchProducts();
  }

  Future<ProductModel> addProduct(ProductModel product) async {
    try {
      final response =
          await ApiService().postRequest('/api/products', product.toMap());
      if (response.statusCode == 200) {
        _fetchProducts();
        if (UserManager.store!.storeType == StoreType.tiresAndRepairs) {
          return TiresAndRepairsProductModel.fromJson(response.data['product']);
        } else if (UserManager.store!.storeType == StoreType.carWash) {
          return CarWashProductModel.fromJson(response.data['product']);
        } else if (UserManager.store!.storeType == StoreType.restaurant) {
          return RestaurantProductModel.fromJson(response.data['product']);
        }
        return RetailShopProductModel.fromJson(response.data['product']);
      } else {
        final errorResponse = FailedResponseModel.fromJson(response.data);
        throw errorResponse;
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      if (e is DioException) {
        throw FailedResponseModel.fromJson(e.response!.data);
      }
      throw Exception("Failed to add product");
    }
  }

  Future<ProductModel> updateProduct(ProductModel product) async {
    try {
      final response = await ApiService()
          .putRequest('/api/products/${product.id}', product.toMap());
      if (response.statusCode == 200) {
        _fetchProducts();
        if (UserManager.store!.storeType == StoreType.tiresAndRepairs) {
          return TiresAndRepairsProductModel.fromJson(response.data['product']);
        }
        return RetailShopProductModel.fromJson(response.data['product']);
      } else {
        throw FailedResponseModel.fromJson(response.data);
      }
    } catch (e, s) {
      if (e is DioException) {
        throw FailedResponseModel.fromJson(e.response!.data);
      }
      ApiService().logError(e, s);
      throw Exception("Failed to update product");
    }
  }

  void deleteProduct(String id) async {
    try {
      final response = await ApiService().deleteRequest('/api/products/$id');
      if (response.statusCode == 200) {
        _fetchProducts();
      } else {
        Get.snackbar("Delete Product Failed", response.data['message']);
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      Get.snackbar("Delete Product Failed", "Failed to delete product");
    }
  }

  void searchProducts(String query) {
    searchQuery = query;
    filterProducts();
  }

  void searchProductsByLocation(String? location) {
    selectedLocation = location;
    filterProducts();
  }

  void filterProductsByStatus(String? status) {
    selectedStatus = status;
    filterProducts();
  }

  void toggleZeroQuantityFilter(bool value) {
    filterZeroQuantity = value;
    filterProducts();
  }

  void filterProducts() {
    update(['filters']);
    if ((searchQuery == null || (searchQuery ?? '').isEmpty) &&
        selectedLocation == null &&
        selectedStatus == null &&
        !filterZeroQuantity) {
      filteredProducts.value = products;
      calculateTotalCost();
      return;
    }
    filteredProducts.value = products.where((product) {
      if (searchQuery != null && searchQuery!.isNotEmpty) {
        if (!product.name.toLowerCase().contains(searchQuery!.toLowerCase())) {
          return false;
        }
      }
      if (selectedLocation != null) {
        if (product.location != selectedLocation) {
          return false;
        }
      }
      if (selectedStatus != null) {
        if (product is TiresAndRepairsProductModel &&
            product.status.name != selectedStatus) {
          return false;
        }
      }
      if (filterZeroQuantity && product.quantity > 0) {
        return false;
      }

      return true;
    }).toList();

    calculateTotalCost();
  }

  void calculateTotalCost() {
    totalCost = filteredProducts.fold(0, (prev, product) {
      return prev + product.quantity * product.costPrice;
    });
    update(['totalAmount']);
  }

  // void calculateTotalAmount() {
  //   totalAmount = filteredProducts.fold(0, (prev, product) {
  //     return prev + product.quantity * product.costPrice;
  //   });
  //   update(['totalAmount']);
  // }

  void sortProductsByName() {
    if (sortByNameAsc.value) {
      filteredProducts.sort((a, b) => a.name.compareTo(b.name));
    } else {
      filteredProducts.sort((a, b) => b.name.compareTo(a.name));
    }
    sortByNameAsc.value = !sortByNameAsc.value;
  }

  void sortProductsByQuantity() {
    if (sortByQuantityAsc.value) {
      filteredProducts.sort((a, b) => a.quantity.compareTo(b.quantity));
    } else {
      filteredProducts.sort((a, b) => b.quantity.compareTo(a.quantity));
    }
    sortByQuantityAsc.value = !sortByQuantityAsc.value;
  }

  void sortProductsByLocation() {
    if (sortByLocationAsc.value) {
      filteredProducts.sort((a, b) => a.location!.compareTo(b.location!));
    } else {
      filteredProducts.sort((a, b) => b.location!.compareTo(a.location!));
    }
    sortByLocationAsc.value = !sortByLocationAsc.value;
  }

  Future<ProductModel> getProductById(String productId) async {
    try {
      final response =
          await ApiService().getRequest('/api/products/$productId');
      if (response.statusCode == 200) {
        if (UserManager.store!.storeType == StoreType.tiresAndRepairs) {
          return TiresAndRepairsProductModel.fromJson(response.data['product']);
        } else if (UserManager.store!.storeType == StoreType.carWash) {
          return CarWashProductModel.fromJson(response.data['product']);
        } else if (UserManager.store!.storeType == StoreType.restaurant) {
          return RestaurantProductModel.fromJson(response.data['product']);
        } else {
          return RetailShopProductModel.fromJson(response.data['product']);
        }
      } else {
        Get.snackbar("Fetch Product Failed", response.data['message']);
        throw Exception("Failed to fetch product");
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      throw Exception("Failed to fetch product");
    }
  }

  Future<void> exportProductsToExcel() async {
    XlsxUtil().exportProductsToExcel(filteredProducts);
  }

  void updateProductQuantityAndCost(
    TiresAndRepairsProductModel product,
    int quantity,
    double costPrice,
  ) async {
    try {
      final response = await ApiService().putRequest(
        '/api/products/${product.id}/update-quantity-cost',
        {
          'quantity': quantity,
          'costPrice': costPrice,
        },
      );

      if (response.statusCode == 200) {
        _fetchProducts();
      } else {
        Get.snackbar("Update Failed", response.data['message']);
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      Get.snackbar(
          "Update Failed", "Failed to update product quantity and cost");
    }
  }
}
