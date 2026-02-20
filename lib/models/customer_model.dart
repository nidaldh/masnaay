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
