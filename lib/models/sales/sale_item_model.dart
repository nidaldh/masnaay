class SaleItemModel {
  final String id; // Server or UUID
  final String saleId;
  final String productId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? offlineId;
  final bool needsSync;
  final String? createdBy;
  final String? updatedBy;

  SaleItemModel({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.offlineId,
    this.needsSync = false,
    this.createdBy,
    this.updatedBy,
  });

  factory SaleItemModel.fromMap(Map<String, dynamic> map) {
    return SaleItemModel(
      id: map['id'],
      saleId: map['sale_id'],
      productId: map['product_id'],
      quantity: map['quantity'],
      unitPrice: (map['unit_price'] as num).toDouble(),
      totalPrice: (map['total_price'] as num).toDouble(),
      offlineId: map['offline_id'],
      needsSync: (map['needs_sync'] ?? 0) == 1,
      createdBy: map['created_by'],
      updatedBy: map['updated_by'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sale_id': saleId,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'offline_id': offlineId,
      'needs_sync': needsSync ? 1 : 0,
      'created_by': createdBy,
      'updated_by': updatedBy,
    };
  }

  // Validation example
  bool get isValid => quantity > 0 && unitPrice >= 0 && totalPrice >= 0;
}
