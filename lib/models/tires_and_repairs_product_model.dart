import 'package:cloud_firestore/cloud_firestore.dart';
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
    required super.addedBy,
    required super.editedBy,
    required super.addedOn,
    required super.editedOn,
    required super.location,
    required this.status,
    required this.brandName,
  });

  factory TiresAndRepairsProductModel.fromDocumentSnapshot(
      DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TiresAndRepairsProductModel(
      id: doc.id,
      name: data['name'] ?? 'error',
      quantity: data['quantity'] ?? 0,
      salePrice: (data['salePrice'] ?? 0).toDouble(),
      costPrice: (data['costPrice'] ?? 0).toDouble(),
      addedBy: data['addedBy'] ?? 'error',
      editedBy: data['editedBy'] ?? 'error',
      addedOn: (data['addedOn'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      editedOn: (data['editedOn'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      location: data['location'] ?? '----------------',
      status:
          TiresAndRepairsProductStatusExtension.fromName(data['status'] ?? ''),
      brandName: data['brandName'] ?? '**************',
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
