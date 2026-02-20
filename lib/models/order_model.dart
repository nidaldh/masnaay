class OrderModel {
  final dynamic id;
  final num totalPrice;
  final num? totalDiscount;
  final num totalCost;
  final String? customerName;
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
    this.totalCost = 0,
    this.customerName,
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
      customerName: json['customerName'],
      unpaidAmount: json['unpaid_amount'],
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

class CashTransaction {
  final dynamic id;
  final num amount;
  final DateTime date;

  CashTransaction({
    required this.amount,
    required this.date,
    this.id,
  });

  factory CashTransaction.fromMap(Map<String, dynamic> data) {
    return CashTransaction(
      amount: data['amount'],
      date: DateTime.parse(data['created_at']),
      id: data['id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'amount': amount, 'created_at': date.toIso8601String(), 'id': id};
  }
}

class CheckReceivable {
  final dynamic id;
  final String checkNumber;
  final String? bankName;
  final String issuerName;
  final num amount;
  final String status;
  final DateTime dueDate;

  CheckReceivable({
    required this.checkNumber,
    required this.issuerName,
    required this.amount,
    required this.status,
    required this.dueDate,
    this.bankName,
    this.id,
  });

  factory CheckReceivable.fromMap(Map<String, dynamic> data) {
    return CheckReceivable(
      checkNumber: data['check_number'],
      bankName: data['bank_name'],
      issuerName: data['issuer_name'],
      amount: data['amount'],
      status: data['status'],
      dueDate: DateTime.parse(data['due_date']),
      id: data['id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'check_number': checkNumber,
      'bank_name': bankName,
      'issuer_name': issuerName,
      'amount': amount,
      'status': status,
      'due_date': dueDate.toIso8601String(),
      'id': id,
    };
  }
}
