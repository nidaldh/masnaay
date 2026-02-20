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
    DateTime? createdAt,
    DateTime? updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'],
      name: json['name'],
      quantity: json['quantity'] ?? 0,
      salePrice: json['salePrice'] ?? 0,
      costPrice: json['costPrice'] ?? 0,
      reservationPrice: json['reservationPrice'] ?? 0,
      isCountable: json['isCountable'] ?? true,
      attributes: json['attributes'] is Map ? json['attributes'] : {},
      barcodes: json['barcodes'] is List ? json['barcodes'].cast<String>() : [],
    );
  }

  Map<String, dynamic> toMap() {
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
    };
  }
}
