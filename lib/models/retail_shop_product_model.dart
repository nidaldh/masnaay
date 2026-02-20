import 'package:cloud_firestore/cloud_firestore.dart';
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
    required super.addedBy,
    required super.editedBy,
    required super.addedOn,
    required super.editedOn,
    required super.location,
    required this.minPrice,
    required this.description,
    required this.quantityPerBox,
  });

  factory RetailShopProductModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return RetailShopProductModel(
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
      location: data['location'] ?? 'unknown',
      minPrice: (data['minPrice'] ?? 0).toDouble(),
      description: data['description'] ?? 'unknown',
      quantityPerBox: data['quantityPerBox'] ?? 0,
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
