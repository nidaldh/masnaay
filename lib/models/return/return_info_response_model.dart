import 'package:mahaly/utils/number_formatter.dart';

class ReturnInfoResponseModel {
  final int id;
  final String returnType;
  final String contactName;
  final num totalAmount;
  final num discount;
  final String? notes;
  final DateTime createdAt;
  final List<ReturnProductInfoModel> products;

  ReturnInfoResponseModel({
    required this.id,
    required this.returnType,
    required this.contactName,
    required this.totalAmount,
    required this.discount,
    this.notes,
    required this.createdAt,
    required this.products,
  });

  factory ReturnInfoResponseModel.fromJson(Map<String, dynamic> json) {
    return ReturnInfoResponseModel(
      id: json['id'] ?? 0,
      returnType: json['return_type'] ?? '',
      contactName: json['contact_name'] ?? '',
      totalAmount: NumExt.fromString(json['total_amount']),
      discount: NumExt.fromString(json['discount']),
      notes: json['notes'],
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      products: (json['products'] as List<dynamic>? ?? [])
          .map((productJson) => ReturnProductInfoModel.fromJson(productJson))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'return_type': returnType,
      'contact_name': contactName,
      'total_amount': totalAmount,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'products': products.map((product) => product.toJson()).toList(),
    };
  }

  bool get hasProducts => products.isNotEmpty;

  bool get isCustomerReturn => returnType == 'customer';

  bool get isSupplierReturn => returnType == 'supplier';

  // Calculate subtotal (total before discount)
  num get subtotal => totalAmount + discount;

  // Format return type for display
  String get displayReturnType =>
      isCustomerReturn ? 'customerReturn' : 'supplierReturn';

  // Format return method based on products
  String get displayReturnMethod =>
      hasProducts ? 'productSpecificReturn' : 'noteOnlyReturn';
}

class ReturnProductInfoModel {
  final String productId;
  final String productName;
  final int quantity;
  final num unitPrice;
  final num totalPrice;

  ReturnProductInfoModel({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory ReturnProductInfoModel.fromJson(Map<String, dynamic> json) {
    return ReturnProductInfoModel(
      productId: json['product_id'] ?? '',
      productName: json['product_name'] ?? '',
      quantity: json['quantity'] ?? 0,
      unitPrice: NumExt.fromString(json['unit_price'] ?? 0),
      totalPrice: NumExt.fromString(json['total_price'] ?? 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
    };
  }
}
