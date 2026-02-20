import 'package:mahaly/const/enums.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/bank_model.dart';
import 'package:mahaly/models/check_contact_model.dart';

class CheckModel {
  final dynamic id;
  final String checkNumber;
  final BankModel? bank;
  final String? issuerName;
  final CheckContactModel? paidTo;
  final CheckContactModel? receivedFrom;
  final num amount;
  DateTime? dueDate;
  final CheckStatus status;
  final CheckType? _type; // Internal type field

  CheckModel({
    required this.checkNumber,
    this.bank,
    this.issuerName,
    this.paidTo,
    this.receivedFrom,
    required this.amount,
    this.dueDate,
    this.status = CheckStatus.pending,
    this.id,
    CheckType? type,
  }) : _type = type;

  /// Get the check type. If not explicitly set, determine based on presence of paidTo/receivedFrom
  CheckType get type {
    if (_type != null) return _type;

    // Determine type based on the data structure
    if (paidTo != null) {
      return CheckType.payable; // We're paying to someone
    } else if (receivedFrom != null) {
      return CheckType.receivable; // We're receiving from someone
    }

    return CheckType.payable;
  }

  factory CheckModel.fromJson(Map<String, dynamic> json, {CheckType? type}) {
    return CheckModel(
      checkNumber: json['check_number'],
      bank: json['bank'] != null ? BankModel.fromJson(json['bank']) : null,
      issuerName: json['issuer_name'],
      paidTo: json['paid_to'] != null
          ? CheckContactModel.fromJson(json['paid_to'])
          : null,
      receivedFrom: json['received_from'] != null
          ? CheckContactModel.fromJson(json['received_from'])
          : null,
      amount: json['amount'],
      dueDate:
          json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      status: CheckStatus.fromCode(json['status']),
      id: json['id'],
      type: type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'check_number': checkNumber,
      'bank_id': bank?.id,
      'issuer_name': issuerName,
      'paid_to_id': paidTo?.id,
      'received_from_id': receivedFrom?.id,
      'amount': amount,
      'due_date': dueDate?.toIso8601String(),
      'status': status.code,
    };
  }
}
