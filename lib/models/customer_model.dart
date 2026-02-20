class CustomerModel {
  dynamic id;
  String name;
  String phoneNumber;
  num debt;

  CustomerModel({
    this.id,
    required this.name,
    required this.phoneNumber,
    this.debt = 0,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      debt: json['debt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
    };
  }
}

class CustomerOrderModel {
  String id;
  double total;
  num paidAmount;
  DateTime createdOn;

  CustomerOrderModel({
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
  receivableCheck('receivable_check');

  final String code;

  const PaymentType(this.code);

  static PaymentType fromCode(String code) {
    switch (code) {
      case 'cash':
        return PaymentType.cash;
      case 'receivable_check':
        return PaymentType.receivableCheck;
      default:
        throw Exception('Invalid PaymentType code');
    }
  }
}

class CustomerPayment {
  dynamic id;
  PaymentType type;
  num amount;
  DateTime createdAt;
  String? checkNumber;
  String? issuerName;
  String? status;
  DateTime? dueDate;
  String? bank;

  CustomerPayment({
    required this.id,
    required this.type,
    required this.amount,
    required this.createdAt,
    this.checkNumber,
    this.issuerName,
    this.status,
    this.dueDate,
    this.bank,
  });

  factory CustomerPayment.fromJson(Map<String, dynamic> json) {
    return CustomerPayment(
      id: json['id'],
      type: PaymentType.fromCode(json['type']),
      amount: json['amount'],
      createdAt: DateTime.parse(json['created_at']),
      checkNumber: json['check_number'],
      issuerName: json['issuer_name'],
      status: json['status'],
      dueDate:
          json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      bank: json['bank'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.code,
      'amount': amount,
      'created_at': createdAt,
      'check_number': checkNumber,
      'issuer_name': issuerName,
      'status': status,
      'due_date': dueDate,
      'bank': bank,
    };
  }
}
