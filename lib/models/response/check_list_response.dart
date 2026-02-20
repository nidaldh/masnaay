import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';

class CheckListResponse {
  final bool success;
  final String message;
  final List<CheckModel> checks;
  final num payableAmount;

  CheckListResponse({
    required this.success,
    required this.message,
    required this.checks,
    required this.payableAmount,
  });

  factory CheckListResponse.fromJson(Map<String, dynamic> json,
      {CheckType? checkType}) {
    return CheckListResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      checks: (json['checks'] as List<dynamic>?)
              ?.map((checkJson) =>
                  CheckModel.fromJson(checkJson, type: checkType))
              .toList() ??
          [],
      payableAmount: json['payable_amount'] ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'checks': checks.map((check) => check.toJson()).toList(),
      'payable_amount': payableAmount,
    };
  }
}
