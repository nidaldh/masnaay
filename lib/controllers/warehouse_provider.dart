import 'package:flutter/material.dart'; // Added for BuildContext
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/warehouse_product_model.dart';
import 'package:mahaly/models/response/product/warehouse_product_list_response.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';

class WarehouseProvider extends ChangeNotifier {
  List<WarehouseProduct> warehouseProducts = [];
  List<WarehouseProduct> filteredWarehouseProducts = [];
  bool isLoading = false;

  final String baseUri = '/api/warehouse-products';

  WarehouseProvider() {
    fetchWarehouseProducts();
  }

  void fetchWarehouseProducts({BuildContext? context}) async {
    // Added context
    isLoading = true;
    notifyListeners();

    try {
      final response = await ApiClient.get(baseUri);
      if (response.statusCode == 200) {
        final responseModel =
            WarehouseProductListResponse.fromJson(response.data);
        warehouseProducts = responseModel.products ?? [];
        filteredWarehouseProducts = warehouseProducts;
      } else {
        if (context != null) {
          errorSnackBar(context, "فشل في جلب المنتجات من المستودع.");
        }
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      if (context != null) {
        errorSnackBar(context, "فشل في جلب المنتجات من المستودع.");
      }
    }

    isLoading = false;
    notifyListeners();
  }

  void filterProductsByName(String name) {
    if (name.isEmpty) {
      filteredWarehouseProducts = warehouseProducts;
    } else {
      filteredWarehouseProducts = warehouseProducts
          .where((product) =>
              product.productName.toLowerCase().contains(name.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  void addProductToWarehouse(
    // Added context
    BuildContext? context,
    ProductModel product,
    int quantity,
    num costPrice,
  ) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await ApiClient.post(
        baseUri,
        {
          'productId': product.id,
          'quantity': quantity,
          'costPrice': costPrice,
        },
      );

      if (response.statusCode == 200) {
        fetchWarehouseProducts();
      } else {
        if (context != null) {
          errorSnackBar(context, "فشل في إضافة المنتج إلى المستودع.");
        }
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      if (context != null) {
        errorSnackBar(context, "فشل في إضافة المنتج إلى المستودع.");
      }
    }

    isLoading = false;
    notifyListeners();
  }

  void moveProductToMainList(
      BuildContext? context, WarehouseProduct product, int quantity) async {
    // Added context
    isLoading = true;
    notifyListeners();

    try {
      final response = await ApiClient.put(
        '/api/v1/products/${product.id}/move-quantity-from-warehouse',
        {
          'quantity': quantity,
        },
      );

      if (response.statusCode == 200) {
        fetchWarehouseProducts();
        // Provider equivalent would be updated here
        // A ProductProvider instance would need to be accessed to refresh products
      } else {
        if (context != null) {
          errorSnackBar(context, "فشل في نقل المنتج إلى القائمة الرئيسية.");
        }
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      if (context != null) {
        errorSnackBar(context, "فشل في نقل المنتج إلى القائمة الرئيسية.");
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void updateProductInWarehouse(
    // Added context
    BuildContext? context,
    WarehouseProduct product,
    int quantity,
    double costPrice,
  ) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await ApiClient.put(
        '$baseUri/${product.id}',
        {
          'quantity': quantity,
          'costPrice': costPrice,
        },
      );

      if (response.statusCode == 200) {
        fetchWarehouseProducts();
      } else {
        if (context != null) {
          errorSnackBar(context, "فشل في تحديث المنتج في المستودع.");
        }
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      if (context != null) {
        errorSnackBar(context, "فشل في تحديث المنتج في المستودع.");
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
