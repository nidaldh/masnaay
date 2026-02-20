import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerModel {
  String id;
  String name;
  String phoneNumber;
  DateTime createdOn;

  CustomerModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.createdOn,
  });

  factory CustomerModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    return CustomerModel(
      id: doc.id,
      name: doc['name'],
      phoneNumber: doc['phoneNumber'],
      createdOn: (doc['createdOn'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'createdOn': createdOn,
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

  factory CustomerOrderModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    return CustomerOrderModel(
      id: doc.id,
      total: doc['total'],
      paidAmount: doc['paidAmount'],
      createdOn: (doc['createdOn'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'total': total,
      'paidAmount': paidAmount,
      'createdOn': createdOn,
    };
  }
}
