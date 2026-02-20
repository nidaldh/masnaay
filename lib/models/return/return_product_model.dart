// Return product model for individual products in returns
class ReturnProductModel {
  final num? id;
  final String productId;
  final String productName;
  final num quantity;
  final num unitPrice;

  ReturnProductModel({
    this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  factory ReturnProductModel.fromJson(Map<String, dynamic> json) {
    return ReturnProductModel(
      id: json['id'],
      productId: json['product_id']?.toString() ?? '',
      productName: json['product_name']?.toString() ?? '',
      quantity: json['quantity'] ?? 0,
      unitPrice: json['unit_price'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
    };
  }

  // Calculate total price for this product
  num get totalPrice => quantity * unitPrice;

  // Create a copy with updated values
  ReturnProductModel copyWith({
    num? id,
    String? productId,
    String? productName,
    num? quantity,
    num? price,
  }) {
    return ReturnProductModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: price ?? unitPrice,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReturnProductModel &&
        other.productId == productId &&
        other.productName == productName;
  }

  @override
  int get hashCode => productId.hashCode ^ productName.hashCode;

  @override
  String toString() {
    return 'ReturnProductModel(id: $id, productId: $productId, productName: $productName, quantity: $quantity, price: $unitPrice)';
  }
}
