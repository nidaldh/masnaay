import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/response_model.dart';

class ContactListResponse extends BaseResponseModel {
  ContactListResponse({
    super.message,
    super.success,
    required this.contacts,
  });

  final List<ContactModel> contacts;

  factory ContactListResponse.fromJson(Map<String, dynamic> json) {
    return ContactListResponse(
      message: json['message'],
      success: json['success'],
      contacts: List<ContactModel>.from(
          json['contacts'].map((x) => ContactModel.fromJson(x))),
    );
  }
}
