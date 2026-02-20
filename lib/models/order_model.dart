import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final List<Map<String, dynamic>> products;
  final double totalPrice;
  final double? totalDiscount;
  final DateTime date;

  OrderModel({
    required this.id,
    required this.products,
    required this.totalPrice,
    this.totalDiscount,
    required this.date,
  });

  factory OrderModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return OrderModel(
      id: doc.id,
      products: List<Map<String, dynamic>>.from(data['products']),
      totalPrice: data['totalPrice'],
      totalDiscount:
          data.containsKey('totalDiscount') ? data['totalDiscount'] : null,
      date: (data['date'] as Timestamp).toDate(),
    );
  }
}
