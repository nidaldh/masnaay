class PurchaseModel {
  final int id;
  final dynamic contactId;
  final String? contactName;
  final num total;
  final num subtotal;
  final num? discount;
  final num? unpaidAmount;
  final String? notes;
  final String date;
  final List<PurchaseProductModel> products;

  PurchaseModel({
    required this.id,
    this.contactId,
    required this.total,
    this.unpaidAmount,
    this.contactName,
    this.notes,
    required this.date,
    this.products = const [],
    required this.subtotal,
    this.discount,
  });

  factory PurchaseModel.fromJson(Map<String, dynamic> json) {
    return PurchaseModel(
      id: json['id'],
      contactId: json['contact_id'],
      total: json['total'],
      contactName: json['contact_name'],
      unpaidAmount: json['unpaid_amount'],
      notes: json['notes'],
      date: json['date'],
      products: (json['products'] as List<dynamic>?)
              ?.map((product) => PurchaseProductModel.fromJson(product))
              .toList() ??
          [],
      subtotal: json['sub_total'] ?? json['total'],
      discount: json['discount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contact_id': contactId,
      'total': total,
      'unpaidAmount': unpaidAmount,
      'notes': notes,
      'date': date,
      'products': products.map((product) => product.toJson()).toList(),
      'sub_total': subtotal,
      'discount': discount,
    };
  }
}

class PurchaseProductModel {
  final num? id;
  final String productId;
  final String productName;
  final num quantity;
  final num price;

  PurchaseProductModel({
    this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory PurchaseProductModel.fromJson(Map<String, dynamic> json) {
    return PurchaseProductModel(
      id: json['id'],
      productId: json['product_id'],
      productName: json['product_name'],
      quantity: json['quantity'],
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'price': price,
    };
  }
}
