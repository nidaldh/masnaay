
class ProductModel {
  dynamic id;
  String name;
  int quantity;
  num salePrice;
  num costPrice;
  String? location;

  ProductModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.salePrice,
    required this.costPrice,
    this.location,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'],
      name: json['name'],
      quantity: json['quantity'],
      salePrice: json['salePrice'],
      costPrice: json['costPrice'],
      location: json['location'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'salePrice': salePrice,
      'costPrice': costPrice,
      'location': location,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductModel && other.id == id;
  }
}
