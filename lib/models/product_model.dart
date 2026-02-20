import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  String id;
  String name;
  int quantity;
  num salePrice;
  num costPrice;
  String addedBy;
  String editedBy;
  DateTime addedOn;
  DateTime editedOn;
  String? location;

  ProductModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.salePrice,
    required this.costPrice,
    required this.addedBy,
    required this.editedBy,
    required this.addedOn,
    required this.editedOn,
    this.location,
  });

  factory ProductModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ProductModel(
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
      location: data['location'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'salePrice': salePrice,
      'costPrice': costPrice,
      'addedBy': addedBy,
      'editedBy': editedBy,
      'addedOn': addedOn,
      'editedOn': editedOn,
      'location': location,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductModel && other.id == id;
  }
}
