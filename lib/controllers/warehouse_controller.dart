import 'package:get/get.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/warehouse_product_model.dart';
import 'package:mahaly/models/response/product/warehouse_product_list_response.dart';
import 'package:mahaly/utils/api_serice.dart';

class WarehouseController extends GetxController {
  List<WarehouseProduct> warehouseProducts = [];
  List<WarehouseProduct> filteredWarehouseProducts = [];
  bool isLoading = false;

  final String baseUri = '/api/warehouse-products';

  @override
  void onInit() {
    super.onInit();
    fetchWarehouseProducts();
  }

  void fetchWarehouseProducts() async {
    isLoading = true;
    update(['warehouseProducts']);
    try {
      final response = await ApiService().getRequest(baseUri);
      if (response.statusCode == 200) {
        final responseModel =
            WarehouseProductListResponse.fromJson(response.data);
        warehouseProducts = responseModel.products ?? [];
        filteredWarehouseProducts = warehouseProducts;
      } else {
        Get.snackbar('خطأ', 'فشل في جلب المنتجات من المستودع.');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      Get.snackbar('خطأ', 'فشل في جلب المنتجات من المستودع.');
    }
    isLoading = false;
    update(['warehouseProducts']);
  }

  void filterProductsByName(String name) {
    if (name.isEmpty) {
      filteredWarehouseProducts = warehouseProducts;
    } else {
      filteredWarehouseProducts = warehouseProducts
          .where(
            (product) => (product)
                .productName
                .toLowerCase()
                .contains(name.toLowerCase()),
          )
          .toList();
    }
    update(['warehouseProducts']);
  }

  void addProductToWarehouse(
    ProductModel product,
    int quantity,
    num costPrice,
  ) async {
    isLoading = true;
    update(['warehouseProducts']);

    try {
      final response = await ApiService().postRequest(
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
        Get.snackbar('خطأ', 'فشل في إضافة المنتج إلى المستودع.');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      Get.snackbar('خطأ', 'فشل في إضافة المنتج إلى المستودع.');
    }

    isLoading = false;
  }

  void moveProductToMainList(WarehouseProduct product, int quantity) async {
    isLoading = true;
    update(['warehouseProducts']);
    try {
      final response = await ApiService().putRequest(
        '/api/products/${product.id}/move-quantity-from-warehouse',
        {
          'quantity': quantity,
        },
      );

      if (response.statusCode == 200) {
        fetchWarehouseProducts();
        Get.find<ProductController>().refreshProducts();
      } else {
        Get.snackbar('خطأ', 'فشل في نقل المنتج إلى القائمة الرئيسية.');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      Get.snackbar('خطأ', 'فشل في نقل المنتج إلى القائمة الرئيسية.');
    } finally {
      isLoading = false;
      update(['warehouseProducts']);
    }
  }

  void updateProductInWarehouse(
    WarehouseProduct product,
    int quantity,
    double costPrice,
  ) async {
    isLoading = true;
    update(['warehouseProducts']);
    try {
      final response = await ApiService().putRequest(
        '$baseUri/${product.id}',
        {
          'quantity': quantity,
          'costPrice': costPrice,
        },
      );

      if (response.statusCode == 200) {
        fetchWarehouseProducts();
      } else {
        Get.snackbar('خطأ', 'فشل في تحديث المنتج في المستودع.');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      Get.snackbar('خطأ', 'فشل في تحديث المنتج في المستودع.');
    } finally {
      isLoading = false;
      update(['warehouseProducts']);
    }
  }
}
