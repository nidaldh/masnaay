import 'product_model.dart';

class RetailShopProductModel extends ProductModel {
  num minPrice;
  String description;
  int quantityPerBox;

  RetailShopProductModel({
    required super.id,
    required super.name,
    required super.quantity,
    required super.salePrice,
    required super.costPrice,
    required super.location,
    required this.minPrice,
    required this.description,
    required this.quantityPerBox,
  });

  factory RetailShopProductModel.fromJson(Map<String, dynamic> json) {
    return RetailShopProductModel(
      id: json['_id'],
      name: json['name'],
      quantity: json['quantity'],
      salePrice: json['salePrice'],
      costPrice: json['costPrice'],
      location: json['location'],
      minPrice: json['minPrice'],
      description: json['description'] ?? '',
      quantityPerBox: json['quantityPerBox'],
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final map = super.toMap();
    map.addAll({
      'minPrice': minPrice,
      'description': description,
      'quantityPerBox': quantityPerBox,
    });
    return map;
  }
}
