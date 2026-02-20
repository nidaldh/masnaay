import 'package:mahaly/models/product/product_model.dart';

class ProductListResponseModel {
  final List<ProductModel> products;

  ProductListResponseModel({required this.products});

  factory ProductListResponseModel.fromJson(Map<String, dynamic> json) {
    return ProductListResponseModel(
      products: (json['products'] as List).map((product) {
        return ProductModel.fromJson(product);
      }).toList(),
    );
  }
}
