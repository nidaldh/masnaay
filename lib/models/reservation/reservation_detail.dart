import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/reservation/reservation_status.dart';
import 'package:mahaly/utils/number_formatter.dart';

class ReservationDetail {
  final int id;
  final String productId;
  final String productName;
  final ReservationContact contact;
  final int quantity;
  final DateTime reservationStartDate;
  final DateTime reservationEndDate;
  final ReservationStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ReservationHistory> history;
  final num price;
  final num totalPrice;
  final num unpaidAmount;

  ReservationDetail({
    required this.id,
    required this.productId,
    required this.productName,
    required this.contact,
    required this.quantity,
    required this.reservationStartDate,
    required this.reservationEndDate,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.history,
    required this.price,
    required this.totalPrice,
    this.unpaidAmount = 0,
  });

  factory ReservationDetail.fromJson(Map<String, dynamic> json) {
    return ReservationDetail(
      id: json['id'] as int,
      productId: json['product_id'] as String,
      productName: json['product_name'] as String,
      contact:
          ReservationContact.fromJson(json['contact'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
      reservationStartDate: DateTime.parse(json['reservation_start_date']),
      reservationEndDate: DateTime.parse(json['reservation_end_date']),
      status: ReservationStatus.fromString(json['status']),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      history: (json['history'] as List<dynamic>)
          .map((e) => ReservationHistory.fromJson(e as Map<String, dynamic>))
          .toList(),
      price: NumExt.fromString(json['price']),
      totalPrice: NumExt.fromString(json['total_price']),
      unpaidAmount: NumExt.fromString(json['unpaid_amount']),
    );
  }
}

class ReservationContact extends ContactModel {
  final dynamic id;
  final String name;
  final String phone;

  ReservationContact({
    required this.id,
    required this.name,
    required this.phone,
  }) : super(
          id: id,
          name: name,
          phone: phone,
          type: ContactType.customer,
        );

  factory ReservationContact.fromJson(Map<String, dynamic> json) {
    return ReservationContact(
      id: json['id'],
      name: json['name'] as String,
      phone: json['phone'] as String,
    );
  }
}

class ReservationHistory {
  final dynamic id;
  final ReservationStatus newStatus;
  final String userName;
  final String? changeReason;
  final DateTime createdAt;

  ReservationHistory({
    required this.id,
    required this.newStatus,
    required this.userName,
    this.changeReason,
    required this.createdAt,
  });

  factory ReservationHistory.fromJson(Map<String, dynamic> json) {
    return ReservationHistory(
      id: json['id'],
      newStatus: ReservationStatus.fromString(json['new_status']),
      userName: json['user_name'] as String,
      changeReason: json['change_reason'] as String?,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
