import 'product_model.dart';

class RestaurantProductModel extends ProductModel {
  bool countable;

  RestaurantProductModel({
    required super.id,
    required super.name,
    required super.quantity,
    required super.salePrice,
    required super.costPrice,
    this.countable = false,
  });

  factory RestaurantProductModel.fromJson(Map<String, dynamic> json) {
    return RestaurantProductModel(
      id: json['_id'],
      name: json['name'],
      quantity: json['quantity'],
      salePrice: json['salePrice'],
      costPrice: json['costPrice'],
      countable: json['countable'],
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final map = super.toMap();
    map.addAll({
      'countable': countable,
    });
    return map;
  }
}
