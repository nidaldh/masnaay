import 'package:mahaly/models/response/response_model.dart';
import 'package:mahaly/models/product/warehouse_product_model.dart';

class WarehouseProductListResponse extends BaseResponseModel {
  WarehouseProductListResponse({
    super.success,
    super.message,
    this.products,
  });

  final List<WarehouseProduct>? products;

  factory WarehouseProductListResponse.fromJson(Map<String, dynamic> json) =>
      WarehouseProductListResponse(
        success: json["success"],
        message: json["message"],
        products: List<WarehouseProduct>.from(
          json["products"].map(
            (x) => WarehouseProduct.fromJson(x),
          ),
        ),
      );
}
