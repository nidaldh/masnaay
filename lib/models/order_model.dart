import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final dynamic id;
  final num totalPrice;
  final num? totalDiscount;
  final num totalCost;
  final String? customerName;
  final num paidAmount;
  final DateTime date;
  final List<OrderTransactionModel>? transactions;
  final List<OrderProduct>? products;

  OrderModel({
    required this.id,
    required this.products,
    required this.totalPrice,
    required this.paidAmount,
    required this.totalDiscount,
    required this.date,
    this.totalCost = 0,
    this.customerName,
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
      paidAmount: data['paidAmount'] ?? data['totalPrice'],
      transactions: data.containsKey('transactions')
          ? (data['transactions'] as List)
              .map((e) => OrderTransactionModel.fromMap(e))
              .toList()
          : [],
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      products: json.containsKey('products')
          ? (json['products'] as List)
              .map((e) => OrderProduct.fromMap(e))
              .toList()
          : [],
      totalPrice: json['totalPrice'],
      totalDiscount: json['totalDiscount'],
      totalCost: json['totalCost'] ?? 0,
      date: DateTime.parse(json['created_at']),
      customerName: json['customerName'],
      paidAmount: json['paidAmount'],
      transactions: json.containsKey('transactions')
          ? (json['transactions'] as List)
              .map((e) => OrderTransactionModel.fromMap(e))
              .toList()
          : [],
    );
  }
}

class OrderTransactionModel {
  dynamic id;
  num amount;
  DateTime date;

  OrderTransactionModel({
    required this.amount,
    required this.date,
    this.id,
  });

  factory OrderTransactionModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    return OrderTransactionModel(
      amount: doc['amount'],
      date: (doc['date'] as Timestamp).toDate(),
      id: doc.id,
    );
  }

  factory OrderTransactionModel.fromMap(Map<String, dynamic> data) {
    return OrderTransactionModel(
      amount: data['amount'],
      date: DateTime.parse(data['date']),
      id: data['id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'amount': amount, 'date': date, 'id': id};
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
