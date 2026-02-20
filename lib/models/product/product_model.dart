import 'dart:convert';
import 'package:mahaly/utils/number_formatter.dart';

class ProductModel {
  dynamic id;
  String name;
  num quantity;
  num salePrice;
  num? costPrice;
  num? reservationPrice;
  bool isCountable;
  Map<String, dynamic> attributes;
  List<String>? barcodes;
  String? group;

  // Offline cache fields
  bool isCached;
  DateTime? lastSyncedAt;

  ProductModel({
    this.id,
    this.attributes = const {},
    required this.name,
    required this.quantity,
    required this.salePrice,
    this.costPrice,
    this.reservationPrice,
    this.isCountable = true,
    this.barcodes,
    this.group,
    this.isCached = false,
    this.lastSyncedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'],
      name: json['name'],
      quantity: NumExt.fromString(json['quantity']),
      salePrice: NumExt.fromString(json['salePrice']),
      costPrice: NumExt.fromString(json['costPrice']),
      reservationPrice: NumExt.fromString(json['reservationPrice']),
      isCountable: json['isCountable'] ?? true,
      attributes: json['attributes'] is Map ? json['attributes'] : {},
      barcodes: json['barcodes'] is List ? json['barcodes'].cast<String>() : [],
      group: json['group'],
      isCached: json['isCached'] ?? false,
      lastSyncedAt: json['lastSyncedAt'] != null
          ? DateTime.tryParse(json['lastSyncedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'name': name,
      'quantity': quantity,
      'salePrice': salePrice,
      if (costPrice != null) 'costPrice': costPrice,
      if (reservationPrice != null) 'reservationPrice': reservationPrice,
      'isCountable': isCountable,
      'attributes': attributes,
      'barcodes': barcodes,
      'group': group,
      'isCached': isCached,
      'lastSyncedAt': lastSyncedAt?.toIso8601String(),
    };
  }

  /// For SQLite: serialize attributes/barcodes as JSON string
  Map<String, dynamic> toMap() {
    return {
      'product_id': id,
      'name': name,
      'quantity': quantity,
      'sale_price': salePrice,
      if (costPrice != null) 'cost_price': costPrice,
      if (reservationPrice != null) 'reservation_price': reservationPrice,
      'is_countable': isCountable ? 1 : 0,
      'attributes': jsonEncode(attributes),
      'barcodes': jsonEncode(barcodes ?? []),
      if (group != null) 'group': group,
      'is_cached': isCached ? 1 : 0,
      'last_synced_at': lastSyncedAt?.toIso8601String(),
    };
  }

  /// For SQLite: deserialize from DB map
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['product_id'],
      name: map['name'],
      quantity: NumExt.fromString(map['quantity']),
      salePrice: NumExt.fromString(map['sale_price']),
      costPrice: NumExt.fromString(map['cost_price']),
      reservationPrice: NumExt.fromString(map['reservation_price']),
      isCountable: map['is_countable'] == 1,
      attributes: _parseJsonField(map['attributes']),
      barcodes: (map['barcodes'] != null && map['barcodes'] is String)
          ? List<String>.from(jsonDecode(map['barcodes']))
          : [],
      group: map['group'],
      isCached: map['is_cached'] == 1,
      lastSyncedAt: map['last_synced_at'] != null
          ? DateTime.tryParse(map['last_synced_at'])
          : null,
    );
  }

  static Map<String, dynamic> _parseJsonField(dynamic value) {
    if (value == null) return {};
    if (value is Map<String, dynamic>) return value;
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {}
    }
    return {};
  }
}
