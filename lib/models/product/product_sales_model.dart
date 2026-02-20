class ProductSales {
  final List<Sale> sales;

  ProductSales({required this.sales});

  factory ProductSales.fromJson(Map<String, dynamic> json) {
    return ProductSales(
      sales: List<Sale>.from(json['sales'].map((sale) => Sale.fromJson(sale))),
    );
  }

  num get totalSales => sales.fold(0, (total, sale) => total + sale.totalSales);

  int get totalQuantity =>
      sales.fold(0, (total, sale) => total + sale.quantity);

  Map<String, dynamic> toJson() {
    return {
      'sales': sales.map((sale) => sale.toJson()).toList(),
    };
  }
}

class Sale {
  final int quantity;
  final num totalSales;
  final String date;

  Sale({required this.quantity, required this.totalSales, required this.date});

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      quantity: json['quantity'],
      totalSales: num.parse(json['total_sales']),
      date: json['date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'quantity': quantity,
      'total_sales': totalSales,
      'date': date,
    };
  }
}
