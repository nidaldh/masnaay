import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/models/product_model.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';

class WarehouseController extends GetxController {
  DocumentReference storeRef = Get.find<AuthController>().storeRef;
  List<ProductModel> warehouseProducts = [];
  List<ProductModel> filteredWarehouseProducts = [];
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    fetchWarehouseProducts();
  }

  void fetchWarehouseProducts() async {
    isLoading = true;
    try {
      warehouseProducts.clear();
      QuerySnapshot snapshot = await storeRef
          .collection('warehouse')
          .orderBy('editedOn', descending: true)
          .get();
      for (var doc in snapshot.docs) {
        ProductModel product =
            TiresAndRepairsProductModel.fromDocumentSnapshot(doc);
        warehouseProducts.add(product);
      }
      filteredWarehouseProducts = warehouseProducts;
    } catch (e) {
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
          .where((product) => (product as TiresAndRepairsProductModel)
              .name
              .toLowerCase()
              .contains(name.toLowerCase()))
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
      DocumentReference productRef =
          storeRef.collection('warehouse').doc(product.id);
      DocumentSnapshot productDoc = await productRef.get();
      if (productDoc.exists) {
        int existingQuantity = productDoc['quantity'];
        double existingCostPrice = productDoc['costPrice'];
        double newCostPrice =
            ((existingCostPrice * existingQuantity) + (costPrice * quantity)) /
                (existingQuantity + quantity);
        newCostPrice = double.parse(newCostPrice.toStringAsFixed(1));

        await productRef.update({
          'quantity': FieldValue.increment(quantity),
          'costPrice': newCostPrice,
          'editedOn': FieldValue.serverTimestamp(),
          'editedBy': Get.find<AuthController>().auth.currentUser?.uid ?? '',
        });
        product.quantity += quantity;
        product.costPrice = newCostPrice;

        warehouseProducts
            .firstWhere((element) => element.id == product.id)
            .quantity += quantity;

        warehouseProducts
            .firstWhere((element) => element.id == product.id)
            .costPrice = newCostPrice;

        update(['warehouseProducts']);
      } else {
        var newProduct = product.toMap();
        newProduct['quantity'] = quantity;
        newProduct['editedOn'] = FieldValue.serverTimestamp();
        newProduct['editedBy'] =
            Get.find<AuthController>().auth.currentUser?.uid ?? '';
        newProduct['costPrice'] = costPrice;

        await productRef.set(newProduct, SetOptions(merge: true));
        fetchWarehouseProducts();
      }
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إضافة المنتج إلى المستودع.');
    }
    isLoading = false;
  }

  void moveProductToMainList(
    TiresAndRepairsProductModel product,
    int quantity,
  ) async {
    isLoading = true;
    update(['warehouseProducts']);
    try {
      final id = product.id;
      int currentQuantity = product.quantity;
      DocumentSnapshot productDoc =
          await storeRef.collection('products').doc(id).get();
      double existingCostPrice = productDoc['costPrice'];
      int existingQuantity = productDoc['quantity'];
      double newCostPrice = ((existingCostPrice * existingQuantity) +
              (product.costPrice * quantity)) /
          (existingQuantity + quantity);
      newCostPrice = double.parse(newCostPrice.toStringAsFixed(1));
      await storeRef.collection('products').doc(id).set({
        'quantity': FieldValue.increment(quantity),
        'costPrice': newCostPrice,
      }, SetOptions(merge: true));
      if (currentQuantity <= quantity) {
        await storeRef.collection('warehouse').doc(id).delete();
        warehouseProducts.removeWhere((element) => element.id == id);
      } else {
        await storeRef.collection('warehouse').doc(id).update({
          'quantity': FieldValue.increment(-quantity),
        });
        product.quantity = currentQuantity - quantity;
      }
      update(['warehouseProducts']);
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في نقل المنتج إلى القائمة الرئيسية.');
    }
    isLoading = false;
    update(['warehouseProducts']);
  }

  void updateProductInWarehouse(
    TiresAndRepairsProductModel product,
    int quantity,
    double costPrice,
  ) async {
    isLoading = true;
    update(['warehouseProducts']);
    try {
      DocumentReference productRef =
          storeRef.collection('warehouse').doc(product.id);

      await productRef.update({
        'quantity': quantity,
        'costPrice': costPrice,
        'editedOn': FieldValue.serverTimestamp(),
        'editedBy': Get.find<AuthController>().auth.currentUser?.uid ?? '',
      });

      product.quantity = quantity;
      product.costPrice = costPrice;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحديث المنتج في المستودع.');
    }
    isLoading = false;
    update(['warehouseProducts']);
  }
}
