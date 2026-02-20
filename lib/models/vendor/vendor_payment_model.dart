enum PaymentDirection {
  received('received'),
  paid('paid');

  final String code;

  const PaymentDirection(this.code);

  static PaymentDirection fromCode(String code) {
    return PaymentDirection.values.firstWhere((e) => e.code == code);
  }
}

enum PaymentType {
  cash('cash'),
  checkReceivable('check_receivable'),
  checkPayable('check_payable');

  final String code;

  const PaymentType(this.code);

  static PaymentType fromCode(String code) {
    switch (code) {
      case 'check_receivable':
        return checkReceivable;
      case 'check_payable':
        return checkPayable;
      default:
        return cash;
    }
  }

  //is check
  bool get isCheck {
    return this == checkReceivable || this == checkPayable;
  }
}

class PaymentModel {
  final dynamic id;
  final String? checkNumber;
  final String? issuerName;
  final double amount;
  final DateTime? dueDate;
  final String? status;
  final String? bank;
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
    required this.type,
    this.createdAt,
    required this.paymentDirection,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'],
      checkNumber: json['check_number'],
      issuerName: json['issuer_name'],
      amount: json['amount'].toDouble(),
      dueDate:
          json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      status: json['status'],
      bank: json['bank'],
      type: PaymentType.fromCode(json['type']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      paymentDirection: PaymentDirection.fromCode(json['direction']),
    );
  }
}
