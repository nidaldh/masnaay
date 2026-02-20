class WarehouseProduct {
  final int id;
  final String productId;
  final int quantity;
  final num costPrice;
  final String productName;

  WarehouseProduct({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.costPrice,
    required this.productName,
  });

  factory WarehouseProduct.fromJson(Map<String, dynamic> json) {
    return WarehouseProduct(
      id: json['id'],
      productId: json['productId'],
      quantity: json['quantity'],
      costPrice: json['costPrice'],
      productName: json['productName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'quantity': quantity,
      'costPrice': costPrice,
      'productName': productName,
    };
  }
}
