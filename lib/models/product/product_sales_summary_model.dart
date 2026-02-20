class ProductsSalesModel {
  final List<ProductSaleModel> productsSales;

  ProductsSalesModel({required this.productsSales});

  factory ProductsSalesModel.fromJson(Map<String, dynamic> json) {
    return ProductsSalesModel(
      productsSales: List<ProductSaleModel>.from(json['sales']
          .map((productSale) => ProductSaleModel.fromJson(productSale))),
    );
  }

  num get totalSales => productsSales.fold(
      0, (total, productSale) => total + productSale.totalSales);

  int get totalQuantity => productsSales.fold(
      0, (total, productSale) => total + productSale.totalQuantity);

  Map<String, dynamic> toJson() {
    return {
      'productsSales':
          productsSales.map((productSale) => productSale.toJson()).toList(),
    };
  }
}

class ProductSaleModel {
  final String productId;
  final String name;
  final int totalQuantity;
  final num totalSales;

  ProductSaleModel({
    required this.productId,
    required this.name,
    required this.totalQuantity,
    required this.totalSales,
  });

  factory ProductSaleModel.fromJson(Map<String, dynamic> json) {
    return ProductSaleModel(
      productId: json['productId'],
      name: json['name'],
      totalQuantity: int.parse(json['total_quantity']),
      totalSales: num.parse(json['total_sales']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'total_quantity': totalQuantity,
      'total_sales': totalSales,
    };
  }
}
