import 'package:mahaly/const/payment_type.dart';
import 'package:mahaly/utils/number_formatter.dart';

enum PaymentDirection {
  received('received'),
  paid('paid'),
  pay('pay'),
  receive('receive');

  final String code;

  const PaymentDirection(this.code);

  static PaymentDirection fromCode(String code) {
    return PaymentDirection.values.firstWhere((e) => e.code == code);
  }
}

class PaymentModel {
  final num id;
  final String? checkNumber;
  final String? issuerName;
  final double amount;
  final DateTime? dueDate;
  final String? status;
  final String? bank;
  final String? notes;
  final PaymentType type;
  final DateTime? createdAt;
  final PaymentDirection paymentDirection;

  PaymentModel({
    required this.id,
    this.checkNumber,
    this.issuerName,
    required this.amount,
    this.dueDate,
    required this.status,
    this.bank,
    this.notes,
    required this.type,
    this.createdAt,
    required this.paymentDirection,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: NumExt.fromString(json['id']),
      checkNumber: json['check_number'],
      issuerName: json['issuer_name'],
      amount: json['amount'].toDouble(),
      dueDate:
          json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      status: json['status'],
      bank: json['bank'],
      notes: json['notes'],
      type: PaymentType.fromCode(json['type']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      paymentDirection: PaymentDirection.fromCode(json['direction']),
    );
  }
}
