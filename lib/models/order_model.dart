class OrderModel {
  final dynamic id;
  final num totalPrice;
  final num? totalDiscount;
  final num totalCost;
  final String? name;
  final String? notes;
  final dynamic contactId;

  // final num paidAmount;
  final num unpaidAmount;
  final DateTime date;
  final List<OrderProduct>? products;

  OrderModel({
    required this.id,
    required this.products,
    required this.totalPrice,
    // required this.paidAmount,
    required this.unpaidAmount,
    required this.totalDiscount,
    required this.date,
    this.notes,
    this.totalCost = 0,
    this.name,
    this.contactId,
  });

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
      name: json['name'],
      notes: json['notes'],
      unpaidAmount: json['unpaid_amount'],
      contactId: json['contact_id'],
      // paidAmount: json['paidAmount'],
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
