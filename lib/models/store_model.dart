import 'package:mahaly/const/store_type.dart';

class StoreModel {
  final int id;
  final String storeName;
  final StoreType storeType;
  final String userId;
  final String? createdAt;
  final String? updatedAt;

  StoreModel({
    required this.id,
    required this.storeName,
    required this.storeType,
    required this.userId,
    this.createdAt,
    this.updatedAt,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    final storeType2 = StoreTypeExtension.fromId(json['store_type']);
    return StoreModel(
      id: json['id'],
      storeName: json['store_name'],
      storeType: storeType2,
      userId: json['user_id'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_name': storeName,
      'store_type': storeType.toJson(),
      'user_id': userId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
