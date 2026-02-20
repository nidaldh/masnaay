import 'package:mahaly/models/product/new_product_model.dart';

class ProductListResponseModel {
  final List<NewProductModel> products;

  ProductListResponseModel({required this.products});

  factory ProductListResponseModel.fromJson(Map<String, dynamic> json) {
    return ProductListResponseModel(
      products: (json['products'] as List).map((product) {
        return NewProductModel.fromJson(product);
      }).toList(),
    );
  }
}
