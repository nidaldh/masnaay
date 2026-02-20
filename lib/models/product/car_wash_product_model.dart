import 'product_model.dart';

class CarWashProductModel extends ProductModel {
  bool countable;

  CarWashProductModel({
    required super.id,
    required super.name,
    required super.quantity,
    required super.salePrice,
    required super.costPrice,
    this.countable = false,
  });

  factory CarWashProductModel.fromJson(Map<String, dynamic> json) {
    return CarWashProductModel(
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
