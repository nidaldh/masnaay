// Return model for managing product returns
import 'package:mahaly/models/return/return_product_model.dart';
import 'package:mahaly/utils/number_formatter.dart';

enum ReturnType {
  customer, // Customer returns products to store
  vendor // Store returns products to vendor
}

class ReturnModel {
  final int? id;
  final dynamic contactId;
  final String? contactName;
  final ReturnType returnType;
  final num totalAmount;
  final num subtotal;
  final num? discount;
  final String? notes;
  final DateTime date;
  final List<ReturnProductModel> products;
  final bool isNoteOnly; // True for note-only returns without products

  ReturnModel({
    this.id,
    required this.contactId,
    required this.returnType,
    required this.totalAmount,
    required this.subtotal,
    this.contactName,
    this.discount,
    this.notes,
    required this.date,
    this.products = const [],
    this.isNoteOnly = false,
  });

  factory ReturnModel.fromJson(Map<String, dynamic> json) {
    return ReturnModel(
      id: json['id'],
      contactId: json['contact_id'],
      contactName: json['contact_name']?.toString(),
      returnType: ReturnType.values.firstWhere(
        (type) => type.name == json['return_type'],
        orElse: () => ReturnType.customer,
      ),
      totalAmount: NumExt.fromString(json['total_amount']),
      subtotal: NumExt.fromString(json['sub_total'] ?? json['total_amount']),
      discount: NumExt.fromString(json['discount']),
      notes: json['notes'],
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      products: (json['products'] as List<dynamic>?)
              ?.map((product) => ReturnProductModel.fromJson(product))
              .toList() ??
          [],
      isNoteOnly: json['is_note_only'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'contact_id': contactId,
      'contact_name': contactName,
      'return_type': returnType.name,
      'total': totalAmount,
      'sub_total': subtotal,
      if (discount != null) 'discount': discount,
      if (notes != null) 'notes': notes,
      'date': date,
      'products': products.map((product) => product.toJson()).toList(),
      'is_note_only': isNoteOnly,
    };
  }

  // Calculate net total after discount
  num get netTotal => totalAmount - (discount ?? 0);

  // Check if return has products
  bool get hasProducts => products.isNotEmpty;

  // Get formatted return type display text
  String get returnTypeDisplay {
    switch (returnType) {
      case ReturnType.customer:
        return 'مرتجع عميل';
      case ReturnType.vendor:
        return 'مرتجع مورد';
    }
  }

  // Create a copy with updated values
  ReturnModel copyWith({
    int? id,
    dynamic contactId,
    String? contactName,
    ReturnType? returnType,
    num? total,
    num? subtotal,
    num? discount,
    String? notes,
    DateTime? date,
    List<ReturnProductModel>? products,
    bool? isNoteOnly,
  }) {
    return ReturnModel(
      id: id ?? this.id,
      contactId: contactId ?? this.contactId,
      contactName: contactName ?? this.contactName,
      returnType: returnType ?? this.returnType,
      totalAmount: total ?? totalAmount,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      products: products ?? this.products,
      isNoteOnly: isNoteOnly ?? this.isNoteOnly,
    );
  }
}
