class PaymentMethodModel {
  final int id;
  final int? storeId;
  final String name;
  final bool isActive;
  final bool requiresReference;
  final bool isSystem;

  PaymentMethodModel({
    required this.id,
    this.storeId,
    required this.name,
    required this.isActive,
    required this.requiresReference,
    required this.isSystem,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] as int,
      storeId: json['store_id'] as int?,
      name: json['name'] as String,
      isActive: json['is_active'] as bool? ?? true,
      requiresReference: json['requires_reference'] as bool? ?? false,
      isSystem: json['is_system'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'name': name,
      'is_active': isActive,
      'requires_reference': requiresReference,
      'is_system': isSystem,
    };
  }

  PaymentMethodModel copyWith({
    int? id,
    int? storeId,
    String? name,
    bool? isActive,
    bool? requiresReference,
    bool? isSystem,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      requiresReference: requiresReference ?? this.requiresReference,
      isSystem: isSystem ?? this.isSystem,
    );
  }

  /// Check if this is the Cash payment method
  bool isCash() {
    return name.toLowerCase() == 'cash';
  }

  /// Check if this is the Checks payment method
  bool isChecks() {
    return name.toLowerCase() == 'checks';
  }

  /// Check if this payment method can be deleted
  bool canDelete() {
    return !isSystem;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentMethodModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
