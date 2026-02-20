
class CustomerModel {
  dynamic id;
  String name;
  String phoneNumber;

  CustomerModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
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
