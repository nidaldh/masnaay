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
  String? parentId;
  bool isParent;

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
    this.parentId,
    this.isParent = false,
    this.isCached = false,
    this.lastSyncedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      quantity: NumExt.fromString(json['quantity']),
      salePrice: NumExt.fromString(json['salePrice']),
      costPrice: NumExt.fromString(json['costPrice']),
      reservationPrice: NumExt.fromString(json['reservationPrice']),
      isCountable: json['isCountable'] ?? true,
      attributes: json['attributes'] is Map ? json['attributes'] : {},
      barcodes: json['barcodes'] is List ? json['barcodes'].cast<String>() : [],
      group: json['group'],
      parentId: json['parentId'] ?? json['parent_id'],
      isParent: json['isParent'] ?? false,
      isCached: json['isCached'] ?? false,
      lastSyncedAt: json['lastSyncedAt'] != null
          ? DateTime.tryParse(json['lastSyncedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'quantity': quantity,
      'salePrice': salePrice,
      if (costPrice != null) 'costPrice': costPrice,
      if (reservationPrice != null) 'reservationPrice': reservationPrice,
      'isCountable': isCountable,
      'attributes': attributes,
      'barcodes': barcodes,
      'group': group,
      if (parentId != null) 'parent_id': parentId,
      'isParent': isParent,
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
      if (parentId != null) 'parent_id': parentId,
      'is_parent': isParent ? 1 : 0,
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
      parentId: map['parent_id'],
      isParent: map['is_parent'] == 1,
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

  bool get isVariation => parentId != null;
  bool get hasVariations => isParent;

  // Get variation display name
  String get variationDisplayName {
    if (!isVariation) return name;

    // Format: "Parent Name - Color: Red - Size: Large"
    // Note: The actual formatting logic might need more context (like parent name)
    // but for now we'll stick to name if it's already formatted,
    // or if we rely on the name being set correctly at creation.
    // The plan suggests extracting from attributes map, but let's just return name for now
    // as the backend logic creates the name with attributes.
    return name;
  }
}
