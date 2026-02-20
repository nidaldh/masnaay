import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/const/store_type.dart';
import 'package:stocktaking/models/product_model.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';
import 'package:stocktaking/models/retail_shop_product_model.dart';
import 'package:stocktaking/utils/xlsx_util.dart';

class ProductController extends GetxController {
  var products = <ProductModel>[];
  var filteredProducts = <ProductModel>[].obs;
  num totalAmount = 0;
  final AuthController authController = Get.find();

  var sortByNameAsc = false.obs;
  var sortByQuantityAsc = false.obs;
  var sortByLocationAsc = false.obs;
  List<String> locations = [];
  List<String> statuses = [];

  String? selectedStatus;
  String? searchQuery;
  String? selectedLocation;
  bool filterZeroQuantity = false;

  @override
  void onInit() {
    super.onInit();
    _fetchProducts();
  }

  void _fetchProducts() {
    authController.storeRef
        .collection('products')
        .orderBy('editedOn', descending: true)
        .snapshots()
        .listen((snapshot) {
      products = snapshot.docs.map((doc) {
        final location = doc.get('location');
        if (!locations.contains(location)) {
          locations.add(location);
        }
        if (authController.storeType == StoreType.tiresAndRepairs) {
          final status = doc.get('status');
          if (!statuses.contains(status)) {
            statuses.add(status);
          }
        }
        if (authController.storeType == StoreType.tiresAndRepairs) {
          return TiresAndRepairsProductModel.fromDocumentSnapshot(doc);
        } else {
          return RetailShopProductModel.fromDocumentSnapshot(doc);
        }
      }).toList();
      filterProducts();
    });
  }

  Future<void> refreshProducts() async {
    searchQuery = null;
    selectedLocation = null;
    selectedStatus = null;
    update(['filters']);
    _fetchProducts();
  }

  Future<bool> productExists(
    String name,
    String location, {
    String? brand,
    String? status,
  }) async {
    if (authController.storeType == StoreType.tiresAndRepairs) {
      final querySnapshot = await authController.storeRef
          .collection('products')
          .where('name', isEqualTo: name)
          .where('location', isEqualTo: location)
          .where('brandName', isEqualTo: brand)
          .where('status', isEqualTo: status)
          .get();
      return querySnapshot.docs.isNotEmpty;
    }
    final querySnapshot = await authController.storeRef
        .collection('products')
        .where('name', isEqualTo: name)
        .where('location', isEqualTo: location)
        .get();
    return querySnapshot.docs.isNotEmpty;
  }

  Future<String> addProduct(ProductModel product) async {
    if (product is TiresAndRepairsProductModel) {
      if (await productExists(
        product.name,
        product.location,
        brand: product.brandName,
        status: product.status.name,
      )) {
        return '';
      }
    } else {
      if (await productExists(product.name, product.location)) {
        return '';
      }
    }
    final data = await authController.storeRef
        .collection('products')
        .add(product.toMap());
    return data.id;
  }

  Future<void> updateProduct(ProductModel product) async {
    await authController.storeRef
        .collection('products')
        .doc(product.id)
        .update(product.toMap());
  }

  Future<void> updateProductStatus(String productId, String status) async {
    await authController.storeRef
        .collection('products')
        .doc(productId)
        .update({'status': status, 'editedOn': DateTime.now()});
  }

  void deleteProduct(String id) async {
    await authController.storeRef.collection('products').doc(id).delete();
    Get.back();
    //need to check the back screen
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
      calculateTotalAmount();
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

    calculateTotalAmount();
  }

  void calculateTotalAmount() {
    totalAmount = filteredProducts.fold(0, (prev, product) {
      return prev + product.quantity * product.costPrice;
    });
    update(['totalAmount']);
  }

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
      filteredProducts.sort((a, b) => a.location.compareTo(b.location));
    } else {
      filteredProducts.sort((a, b) => b.location.compareTo(a.location));
    }
    sortByLocationAsc.value = !sortByLocationAsc.value;
  }

  Future<ProductModel> getProductById(String productId) async {
    final doc = await authController.storeRef
        .collection('products')
        .doc(productId)
        .get();
    if (authController.storeType == StoreType.tiresAndRepairs) {
      return TiresAndRepairsProductModel.fromDocumentSnapshot(doc);
    } else {
      return RetailShopProductModel.fromDocumentSnapshot(doc);
    }
  }

  Future<void> exportProductsToExcel() async {
    XlsxUtil().exportProductsToExcel(filteredProducts);
  }

  void convertOldProductToNewStore() async {
    final old_products = await FirebaseFirestore.instance
        .collection('products')
        .orderBy('editedOn', descending: false)
        .get();

    for (final doc in old_products.docs) {
      final data = doc.data();
      num minPrice = (data['salePrice'] ?? 0).toDouble();
      num retialPrice = (data['retailPrice'] ?? 0).toDouble();
      num industrialPrice = (data['industrialPrice'] ?? 0).toDouble();

      if (minPrice > retialPrice && retialPrice != 0) {
        minPrice = retialPrice;
      }
      if (minPrice > industrialPrice && industrialPrice != 0) {
        minPrice = industrialPrice;
      }

      final newProduct = RetailShopProductModel(
        id: doc.id,
        name: data['name'] ?? 'error',
        quantity: data['quantity'] ?? 0,
        salePrice: (data['salePrice'] ?? 0).toDouble(),
        costPrice: 0,
        addedBy: data['addedBy'] ?? 'error',
        editedBy: data['editedBy'] ?? 'error',
        addedOn: (data['addedOn'] as Timestamp?)?.toDate() ??
            DateTime.fromMillisecondsSinceEpoch(0),
        editedOn: (data['editedOn'] as Timestamp?)?.toDate() ??
            DateTime.fromMillisecondsSinceEpoch(0),
        location: data['location'] ?? 'unknown',
        minPrice: minPrice,
        description: data['description'] ?? 'unknown',
        quantityPerBox: data['quantityPerBox'] ?? 0,
      );
      await authController.storeRef
          .collection('products')
          .doc(doc.id)
          .set(newProduct.toMap());
    }
  }

  void convertOldSaleToNewStore() async {
    final old_sales = await FirebaseFirestore.instance
        .collection('orders')
        .orderBy('date', descending: false)
        .get();
    for (final doc in old_sales.docs) {
      await authController.storeRef.collection('orders').add(doc.data());
    }
  }
}
