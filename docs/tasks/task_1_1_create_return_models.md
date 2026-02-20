# Task 1.1: Create Return Models

## 📋 Objective

Create the data models required for the return system, including `ReturnModel` and `ReturnProductModel`.

## 🗂️ Files to Create

### 1. Create Return Model

**File:** `lib/models/return/return_model.dart`

```dart
class ReturnModel {
  final int? id;
  final String returnType; // 'customer_return' or 'supplier_return'
  final int contactId;
  final String contactName;
  final double totalAmount;
  final double subTotal;
  final double discount;
  final String? notes;
  final String date;
  final List<ReturnProductModel>? products;
  final int? productsCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool hasProducts;

  ReturnModel({
    this.id,
    required this.returnType,
    required this.contactId,
    required this.contactName,
    required this.totalAmount,
    required this.subTotal,
    this.discount = 0,
    this.notes,
    required this.date,
    this.products,
    this.productsCount,
    required this.createdAt,
    required this.updatedAt,
    this.hasProducts = true,
  });

  factory ReturnModel.fromJson(Map<String, dynamic> json) {
    return ReturnModel(
      id: json['id'],
      returnType: json['return_type'],
      contactId: json['contact_id'],
      contactName: json['contact_name'],
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      subTotal: (json['sub_total'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      notes: json['notes'],
      date: json['date'],
      products: json['products'] != null
          ? (json['products'] as List)
              .map((p) => ReturnProductModel.fromJson(p))
              .toList()
          : null,
      productsCount: json['products_count'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      hasProducts: json['has_products'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'return_type': returnType,
      'contact_id': contactId,
      'contact_name': contactName,
      'total_amount': totalAmount,
      'sub_total': subTotal,
      'discount': discount,
      'notes': notes,
      'date': date,
      'products': products?.map((p) => p.toJson()).toList(),
      'products_count': productsCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'has_products': hasProducts,
    };
  }

  bool get isCustomerReturn => returnType == 'customer_return';
  bool get isSupplierReturn => returnType == 'supplier_return';
}
```

### 2. Create Return Product Model

**File:** `lib/models/return/return_product_model.dart`

```dart
class ReturnProductModel {
  final int? id;
  final String? productId;
  final String productName;
  final double quantity;
  final double unitPrice;
  final double totalPrice;

  ReturnProductModel({
    this.id,
    this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  }) : totalPrice = quantity * unitPrice;

  factory ReturnProductModel.fromJson(Map<String, dynamic> json) {
    return ReturnProductModel(
      id: json['id'],
      productId: json['product_id'],
      productName: json['product_name'],
      quantity: (json['quantity'] ?? 0).toDouble(),
      unitPrice: (json['unit_price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReturnProductModel &&
          runtimeType == other.runtimeType &&
          productId == other.productId &&
          productName == other.productName;

  @override
  int get hashCode => productId.hashCode ^ productName.hashCode;
}
```

## ✅ Completion Criteria

- [ ] `lib/models/return/return_model.dart` created with complete ReturnModel class
- [ ] `lib/models/return/return_product_model.dart` created with complete ReturnProductModel class
- [ ] Both models include proper JSON serialization/deserialization
- [ ] Models follow existing app patterns and naming conventions
- [ ] Computed properties implemented (isCustomerReturn, isSupplierReturn, totalPrice)
- [ ] Proper equality operators implemented for ReturnProductModel

## 📝 Notes

- The models follow the same pattern as existing PurchaseModel and PurchaseProductModel
- ReturnType is represented as string to match API expectations
- Automatic calculation of totalPrice in ReturnProductModel constructor
- Support for both product-specific returns and note-only returns via hasProducts flag
- Proper handling of nullable fields for API compatibility

## 🔗 Dependencies

None - this is a foundation task.

## ⏭️ Next Tasks

After completion, proceed to [Task 1.2: Update App Permissions](./task_1_2_update_app_permissions.md)
