import 'package:flutter/material.dart';
import 'product_model.dart';

class TiresAndRepairsProductModel extends ProductModel {
  TiresAndRepairsProductStatus status;
  String brandName;

  TiresAndRepairsProductModel({
    required super.id,
    required super.name,
    required super.quantity,
    required super.salePrice,
    required super.costPrice,
    required this.status,
    required this.brandName,
  });


  //from json
  factory TiresAndRepairsProductModel.fromJson(Map<String, dynamic> json) {
    return TiresAndRepairsProductModel(
      id: json['_id'],
      name: json['name'],
      quantity: json['quantity'],
      salePrice: json['salePrice'],
      costPrice: json['costPrice'],
      status: TiresAndRepairsProductStatusExtension.fromName(json['status']),
      brandName: json['brandName'],
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final map = super.toMap();
    map.addAll({
      'status': status.name,
      'brandName': brandName,
    });
    return map;
  }
}

enum TiresAndRepairsProductStatus { newProduct, usedProduct, unknown }

extension TiresAndRepairsProductStatusExtension
    on TiresAndRepairsProductStatus {
  String get name {
    switch (this) {
      case TiresAndRepairsProductStatus.newProduct:
        return 'جديد';
      case TiresAndRepairsProductStatus.usedProduct:
        return 'مستعمل';
      default:
        return 'غير معروف';
    }
  }

  int get id {
    switch (this) {
      case TiresAndRepairsProductStatus.newProduct:
        return 0;
      case TiresAndRepairsProductStatus.usedProduct:
        return 1;
      default:
        return -1;
    }
  }

  static TiresAndRepairsProductStatus fromName(String name) {
    switch (name) {
      case 'جديد':
        return TiresAndRepairsProductStatus.newProduct;
      case 'مستعمل':
        return TiresAndRepairsProductStatus.usedProduct;
      default:
        return TiresAndRepairsProductStatus.unknown;
    }
  }

  Color get color {
    switch (this) {
      case TiresAndRepairsProductStatus.newProduct:
        return Colors.green;
      case TiresAndRepairsProductStatus.usedProduct:
        return Colors.orange;
      default:
        return Colors.red;
    }
  }
}
