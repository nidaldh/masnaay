import 'package:mahaly/const/enums.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';

class CheckRequestModel {
  final String checkNumber;
  final dynamic bankId;
  final String? issuerName;
  final num amount;
  final DateTime? dueDate;
  final CheckStatus status;
  final CheckType type;

  CheckRequestModel({
    required this.checkNumber,
    this.bankId,
    this.issuerName,
    required this.amount,
    this.dueDate,
    this.status = CheckStatus.pending,
    required this.type,
  });

  factory CheckRequestModel.fromCheckModel(CheckModel checkModel) {
    return CheckRequestModel(
      checkNumber: checkModel.checkNumber,
      bankId: checkModel.bank?.id,
      issuerName: checkModel.issuerName,
      amount: checkModel.amount,
      dueDate: checkModel.dueDate,
      status: checkModel.status,
      type: checkModel.type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'check_number': checkNumber,
      'bank_id': bankId,
      'issuer_name': issuerName,
      'amount': amount,
      'due_date': dueDate?.toIso8601String(),
      'status': status.code,
      'type': type.name,
    };
  }

  CheckRequestModel copyWith({
    String? checkNumber,
    dynamic bankId,
    String? issuerName,
    String? payeeName,
    num? amount,
    DateTime? dueDate,
    String? customer,
    CheckStatus? status,
    CheckType? type,
  }) {
    return CheckRequestModel(
      checkNumber: checkNumber ?? this.checkNumber,
      bankId: bankId ?? this.bankId,
      issuerName: issuerName ?? this.issuerName,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      type: type ?? this.type,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CheckRequestModel &&
        other.checkNumber == checkNumber &&
        other.bankId == bankId &&
        other.issuerName == issuerName &&
        other.amount == amount &&
        other.dueDate == dueDate &&
        other.status == status &&
        other.type == type;
  }

  @override
  int get hashCode {
    return checkNumber.hashCode ^
        bankId.hashCode ^
        issuerName.hashCode ^
        amount.hashCode ^
        dueDate.hashCode ^
        status.hashCode ^
        type.hashCode;
  }
}
