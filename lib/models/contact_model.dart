import 'package:mahaly/utils/number_formatter.dart';

enum ContactType {
  customer('customer'),
  vendor('vendor');

  final String code;

  const ContactType(this.code);

  static ContactType fromCode(String? code) {
    if (code == 'customer') {
      return ContactType.customer;
    }
    return ContactType.vendor;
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
  String? cityName;
  dynamic cityId;
  String? address;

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
    required this.type,
    this.cityName,
    this.cityId,
    this.address,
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
      cityName: json['city_name'],
      cityId: json['city_id'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toMap({num? balance}) {
    return {
      'name': name,
      'phone': phone,
      'type': type.code,
      'city_id': cityId,
      'address': address,
      if (balance != null) 'balance': balance,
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

