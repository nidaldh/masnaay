import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/response/response_model.dart';

class CustomerListResponse extends BaseResponseModel {
  CustomerListResponse({
    super.message,
    super.success,
    required this.customers,
  });

  final List<CustomerModel> customers;

  factory CustomerListResponse.fromJson(Map<String, dynamic> json) {
    return CustomerListResponse(
      message: json['message'],
      success: json['success'],
      customers: List<CustomerModel>.from(
          json['customers'].map((x) => CustomerModel.fromJson(x))),
    );
  }
}
