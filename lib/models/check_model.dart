import 'package:mahaly/const/enums.dart';
import 'package:mahaly/const/payment_type_enum.dart'; // Import the new enum
import 'package:mahaly/models/bank_model.dart';

class CheckModel {
  final dynamic id;
  final String checkNumber;
  final BankModel? bank;
  final String? issuerName;
  final String? payeeName;
  final num amount;
  DateTime? dueDate;
  final String? customer;
  final CheckStatus status;
  final String? vendor;
  final CheckType type; // Add the type field

  CheckModel({
    required this.checkNumber,
    required this.type, // Make type required
    this.bank,
    this.issuerName,
    this.payeeName,
    required this.amount,
    this.dueDate,
    this.customer,
    this.status = CheckStatus.pending,
    this.id,
    this.vendor,
  });

  factory CheckModel.fromJson(Map<String, dynamic> json) {
    return CheckModel(
      checkNumber: json['check_number'],
      bank: json['bank'] != null ? BankModel.fromJson(json['bank']) : null,
      issuerName: json['issuer_name'],
      payeeName: json['payee_name'],
      amount: json['amount'],
      dueDate: DateTime.parse(json['due_date']),
      customer: json['customer'],
      status: CheckStatus.fromCode(json['status']),
      id: json['id'],
      vendor: json['vendor'],
      // Parse type from JSON (assuming string representation)
      type:
          json['type'] == 'payable' ? CheckType.payable : CheckType.receivable,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'check_number': checkNumber,
      'bank_id': bank?.id,
      'issuer_name': issuerName,
      'payee_name': payeeName,
      'amount': amount,
      'due_date': dueDate?.toIso8601String(),
      'customer': customer,
      'status': status.code,
      // Add type to JSON (using string representation)
      'type': type.name,
    };
  }
}
