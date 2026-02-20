import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/response/response_model.dart';

class OrderListResponse extends BaseResponseModel {
  OrderListResponse({
    super.message,
    super.success,
    required this.orders,
  });

  final List<OrderModel> orders;

  factory OrderListResponse.fromJson(Map<String, dynamic> json) =>
      OrderListResponse(
        orders: List<OrderModel>.from(
            json["orders"].map((x) => OrderModel.fromJson(x))),
      );
}
