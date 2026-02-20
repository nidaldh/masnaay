import 'package:mahaly/utils/number_formatter.dart';

enum ContactType {
  customer('customer'),
  vendor('vendor');

  final String code;

  const ContactType(this.code);

  static ContactType fromCode(String code) {
    switch (code) {
      case 'customer':
        return ContactType.customer;
      case 'vendor':
        return ContactType.vendor;
      default:
        throw Exception('Invalid customerType code');
    }
  }
}

enum BalanceType {
  credit,
  debt;

  const BalanceType();
}

class ContactModel {
  dynamic id;
  String name;
  String phone;
  ContactType type;

  // Private variable for balance (negative = credit, positive = debit)
  num _balance;
  BalanceType balanceType = BalanceType.credit;

  num get balance => _balance;

  bool get hasCredit => _balance < 0;

  bool get hasDebit => _balance > 0;

  num get creditAmount => _balance < 0 ? _balance.abs() : 0;

  num get debitAmount => _balance > 0 ? _balance : 0;

  ContactModel({
    this.id,
    required this.name,
    required this.phone,
    num balance = 0,
    this.type = ContactType.customer,
  }) : _balance = balance {
    if (balance <= 0) {
      balanceType = BalanceType.credit;
    } else {
      balanceType = BalanceType.debt;
    }
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      balance: NumExt.fromString(json['balance']),
      type: ContactType.fromCode(json['type']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'type': type.code,
    };
  }
}

class ContactOrderModel {
  dynamic id;
  double total;
  num paidAmount;
  DateTime createdOn;

  ContactOrderModel({
    required this.id,
    required this.total,
    required this.paidAmount,
    required this.createdOn,
  });

  Map<String, dynamic> toMap() {
    return {
      'total': total,
      'paidAmount': paidAmount,
      'createdOn': createdOn,
    };
  }
}

enum PaymentType {
  cash('cash'),
  payableCheck('payable_check'),
  receivableCheck('receivable_check');

  final String code;

  const PaymentType(this.code);

  static PaymentType fromCode(String code) {
    switch (code) {
      case 'cash':
        return PaymentType.cash;
      case 'receivable_check':
        return PaymentType.receivableCheck;
      case 'payable_check':
        return PaymentType.payableCheck;
      default:
        throw Exception('Invalid PaymentType code');
    }
  }
}
