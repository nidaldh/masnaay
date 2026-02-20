import 'package:mahaly/models/response/response_model.dart';

class FailedResponseModel extends BaseResponseModel {
  final Map<String, dynamic> errors;

  FailedResponseModel({
    super.message,
    super.success,
    required this.errors,
  });

  factory FailedResponseModel.fromJson(Map<String, dynamic> json) {
    return FailedResponseModel(
      success: json['success'],
      message: json['message'],
      errors: json['errors'] == null
          ? {}
          : Map<String, dynamic>.from(json['errors']),
    );
  }
}
