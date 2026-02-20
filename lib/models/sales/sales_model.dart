import 'sale_item_model.dart';

class SalesModel {
  final String id; // Server or UUID
  final String? customerId;
  final double totalAmount;
  final double discountAmount;
  final double taxAmount;
  final String? paymentMethod;
  final String status;
  final String? offlineId; // For offline transactions
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool needsSync;
  final bool isDeleted;
  final List<SaleItemModel> items;

  // Audit fields (optional, for future use)
  final String? createdBy;
  final String? updatedBy;

  SalesModel({
    required this.id,
    this.customerId,
    required this.totalAmount,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.paymentMethod,
    this.status = 'completed',
    this.offlineId,
    required this.createdAt,
    required this.updatedAt,
    this.needsSync = false,
    this.isDeleted = false,
    this.items = const [],
    this.createdBy,
    this.updatedBy,
  });

  factory SalesModel.fromMap(Map<String, dynamic> map,
      {List<SaleItemModel> items = const []}) {
    return SalesModel(
      id: map['id'],
      customerId: map['customer_id'],
      totalAmount: (map['total_amount'] as num).toDouble(),
      discountAmount: (map['discount_amount'] ?? 0).toDouble(),
      taxAmount: (map['tax_amount'] ?? 0).toDouble(),
      paymentMethod: map['payment_method'],
      status: map['status'] ?? 'completed',
      offlineId: map['offline_id'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      needsSync: (map['needs_sync'] ?? 0) == 1,
      isDeleted: (map['is_deleted'] ?? 0) == 1,
      items: items,
      createdBy: map['created_by'],
      updatedBy: map['updated_by'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_id': customerId,
      'total_amount': totalAmount,
      'discount_amount': discountAmount,
      'tax_amount': taxAmount,
      'payment_method': paymentMethod,
      'status': status,
      'offline_id': offlineId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'needs_sync': needsSync ? 1 : 0,
      'is_deleted': isDeleted ? 1 : 0,
      'created_by': createdBy,
      'updated_by': updatedBy,
    };
  }

  // Validation example
  bool get isValid => totalAmount >= 0 && items.isNotEmpty;
}
