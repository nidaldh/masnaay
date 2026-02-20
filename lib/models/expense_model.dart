import 'package:mahaly/models/vendor/payment_model.dart';

class ExpenseModel {
  final int id;
  final String name;
  final String category;
  final String date;
  final num total;
  final num paidAmount;
  final num? unpaidAmount;
  final String createdAt;
  final String updatedAt;
  final List<PaymentModel> payments;

  // Offline-specific fields
  final String? localId;
  final DateTime? lastSyncedAt;
  final bool needsSync;
  final bool isOfflineOnly;
  final String syncStatus;
  final int retryCount;

  ExpenseModel({
    required this.id,
    required this.name,
    required this.category,
    required this.date,
    required this.total,
    required this.paidAmount,
    required this.createdAt,
    required this.updatedAt,
    required this.payments,
    this.unpaidAmount,
    // Offline fields with defaults
    this.localId,
    this.lastSyncedAt,
    this.needsSync = false,
    this.isOfflineOnly = false,
    this.syncStatus = 'synced',
    this.retryCount = 0,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      date: json['date'],
      total: json['total'],
      paidAmount: json['paid_amount'],
      unpaidAmount: json['unpaid_amount'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      payments: json['payments'] == null
          ? []
          : (json['payments'] as List)
              .map((i) => PaymentModel.fromJson(i))
              .toList(),
      // Offline fields from API are always synced
      needsSync: false,
      isOfflineOnly: false,
      syncStatus: 'synced',
    );
  }

  /// Convert to Map for SQLite storage
  Map<String, dynamic> toSqliteMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'date': date,
      'total': total,
      'paid_amount': paidAmount,
      'unpaid_amount': unpaidAmount,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'local_id': localId,
      'last_synced_at': lastSyncedAt?.toIso8601String(),
      'needs_sync': needsSync ? 1 : 0,
      'is_offline_only': isOfflineOnly ? 1 : 0,
      'sync_status': syncStatus,
      'retry_count': retryCount,
      'payments_count': payments.length,
    };
  }

  /// Create from SQLite Map
  factory ExpenseModel.fromSqliteMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      date: map['date'] ?? '',
      total: map['total'] ?? 0,
      paidAmount: map['paid_amount'] ?? 0,
      unpaidAmount: map['unpaid_amount'],
      createdAt: map['created_at'] ?? '',
      updatedAt: map['updated_at'] ?? '',
      payments: [], // Simplified for now, full payment handling can be added later
      localId: map['local_id'],
      lastSyncedAt: map['last_synced_at'] != null
          ? DateTime.tryParse(map['last_synced_at'])
          : null,
      needsSync: (map['needs_sync'] ?? 0) == 1,
      isOfflineOnly: (map['is_offline_only'] ?? 0) == 1,
      syncStatus: map['sync_status'] ?? 'synced',
      retryCount: map['retry_count'] ?? 0,
    );
  }

  /// Create offline expense with local ID
  factory ExpenseModel.createOffline({
    required String name,
    required String category,
    required String date,
    required num total,
    required num paidAmount,
    String? localId,
  }) {
    final now = DateTime.now();
    return ExpenseModel(
      id: 0, // Will be set by server
      name: name,
      category: category,
      date: date,
      total: total,
      paidAmount: paidAmount,
      createdAt: now.toIso8601String(),
      updatedAt: now.toIso8601String(),
      payments: [], // Will be handled separately
      localId: localId ?? 'offline_${now.millisecondsSinceEpoch}',
      needsSync: true,
      isOfflineOnly: true,
      syncStatus: 'pending',
    );
  }

  /// Validation for offline expenses
  bool isValidForOffline() {
    return name.isNotEmpty &&
        category.isNotEmpty &&
        date.isNotEmpty &&
        total > 0 &&
        paidAmount >= 0;
  }

  /// Get validation errors
  List<String> getValidationErrors() {
    List<String> errors = [];
    if (name.isEmpty) errors.add('Expense name is required');
    if (category.isEmpty) errors.add('Category is required');
    if (date.isEmpty) errors.add('Date is required');
    if (total <= 0) errors.add('Total amount must be greater than 0');
    if (paidAmount < 0) errors.add('Paid amount cannot be negative');
    return errors;
  }

  /// Copy with updated sync status
  ExpenseModel copyWithSyncStatus({
    String? syncStatus,
    bool? needsSync,
    DateTime? lastSyncedAt,
    int? retryCount,
    int? id,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      name: name,
      category: category,
      date: date,
      total: total,
      paidAmount: paidAmount,
      unpaidAmount: unpaidAmount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      payments: payments,
      localId: localId,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      needsSync: needsSync ?? this.needsSync,
      isOfflineOnly: isOfflineOnly,
      syncStatus: syncStatus ?? this.syncStatus,
      retryCount: retryCount ?? this.retryCount,
    );
  }
}
