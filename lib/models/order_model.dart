import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final List<OrderProduct> products;
  final num totalPrice;
  final num? totalDiscount;
  final DateTime date;
  final String? customerName;
  final String? customerId;
  final num? paidAmount;
  final List<OrderTransactionModel> transactions;

  OrderModel({
    required this.id,
    required this.products,
    required this.totalPrice,
    this.totalDiscount,
    required this.date,
    this.customerName,
    this.customerId,
    this.paidAmount,
    this.transactions = const [],
  });

  factory OrderModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return OrderModel(
      id: doc.id,
      products: (data['products'] as List)
          .map((e) => OrderProduct.fromMap(e))
          .toList(),
      totalPrice: data['totalPrice'],
      totalDiscount:
          data.containsKey('totalDiscount') ? data['totalDiscount'] : null,
      date: (data['date'] as Timestamp).toDate(),
      customerName: data['customerName'],
      customerId: data['customerId'],
      paidAmount: data['paidAmount'] ?? data['totalPrice'],
      transactions: data.containsKey('transactions')
          ? (data['transactions'] as List)
              .map((e) => OrderTransactionModel.fromMap(e))
              .toList()
          : [],
    );
  }
}

class OrderTransactionModel {
  num paidAmount;
  Timestamp date;

  OrderTransactionModel({
    required this.paidAmount,
    required this.date,
  });

  factory OrderTransactionModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    return OrderTransactionModel(
      paidAmount: doc['paidAmount'],
      date: (doc['date'] as Timestamp),
    );
  }

  factory OrderTransactionModel.fromMap(Map<String, dynamic> data) {
    return OrderTransactionModel(
      paidAmount: data['paidAmount'],
      date: data['date'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'paidAmount': paidAmount,
      'date': date,
    };
  }
}

class OrderProduct {
  final String productId;
  final String name;
  final int quantity;
  final num price;
  final num costPrice;
  final String? location;

  OrderProduct({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
    required this.costPrice,
    this.location,
  });

  factory OrderProduct.fromMap(Map<String, dynamic> data) {
    return OrderProduct(
      productId: data['productId'],
      name: data['name'],
      quantity: data['quantity'],
      price: data['price'],
      costPrice: data['costPrice'] ?? 0,
      location: data['location'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'quantity': quantity,
      'price': price,
      'costPrice': costPrice,
      'location': location,
    };
  }
}
