import 'package:mahaly/models/contact_model.dart';

class VendorModel {
  final dynamic id;
  final String name;
  final String phone;
  final num debt;

  VendorModel({
    this.id,
    required this.name,
    required this.phone,
    this.debt = 0,
  });

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    return VendorModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      debt: json['debt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'type': ContactType.vendor.code,
    };
  }
}
