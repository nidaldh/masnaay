import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StockItem {
  String id;
  final String name;
  final int quantity;
  final double price;

  StockItem(this.id, this.name, this.quantity, this.price);

  StockItem.fromDocumentSnapshot(DocumentSnapshot doc)
      : id = doc.id,
        name = doc['name'],
        quantity = doc['quantity'],
        price = doc['price'];
}

class StockController extends GetxController {
  var items = <StockItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchStockItems();
  }

  void fetchStockItems() {
    FirebaseFirestore.instance.collection('stockItems').snapshots().listen((snapshot) {
      items.value = snapshot.docs.map((doc) => StockItem.fromDocumentSnapshot(doc)).toList();
    });
  }

  void addStockItem(String name, int quantity, double price) {
    FirebaseFirestore.instance.collection('stockItems').add({
      'name': name,
      'quantity': quantity,
      'price': price,
    });
  }

  void deleteStockItem(String id) {
    FirebaseFirestore.instance.collection('stockItems').doc(id).delete();
  }
}