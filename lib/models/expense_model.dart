import 'package:mahaly/models/vendor/vendor_payment_model.dart';

class ExpenseModel {
  final int id;
  final String name;
  final String category;
  final String date;
  final num total;
  final num paidAmount;
  final num? unpaidAmount;
  final int storeId;
  final String createdAt;
  final String updatedAt;
  final List<PaymentModel> payments;

  ExpenseModel({
    required this.id,
    required this.name,
    required this.category,
    required this.date,
    required this.total,
    required this.paidAmount,
    required this.storeId,
    required this.createdAt,
    required this.updatedAt,
    required this.payments,
    this.unpaidAmount,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      date: json['date'],
      total: json['total'],
      paidAmount: json['paid_amount'],
      unpaidAmount: json['unpaid_amount'],
      storeId: json['store_id'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      payments: json['payments'] == null
          ? []
          : (json['payments'] as List)
              .map((i) => PaymentModel.fromJson(i))
              .toList(),
    );
  }
}
