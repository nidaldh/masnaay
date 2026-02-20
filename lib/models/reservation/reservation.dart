import 'package:mahaly/models/reservation/reservation_status.dart';
import 'package:mahaly/utils/number_formatter.dart';

class Reservation {
  final int id;
  final String productName;
  final String contactName;
  final int quantity;
  final DateTime reservationStartDate;
  final DateTime reservationEndDate;
  final ReservationStatus status;
  final String? notes;
  final num price;
  final num totalPrice;
  final num unpaidAmount;

  int get daysCount {
    return reservationEndDate.difference(reservationStartDate).inDays;
  }

  Reservation({
    required this.id,
    required this.productName,
    required this.contactName,
    required this.quantity,
    required this.reservationStartDate,
    required this.reservationEndDate,
    required this.status,
    this.notes,
    required this.price,
    required this.totalPrice,
    this.unpaidAmount = 0,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'] as int,
      productName: json['product_name'] as String,
      contactName: json['contact_name'] ?? '',
      quantity: json['quantity'] as int,
      reservationStartDate: DateTime.parse(json['reservation_start_date']),
      reservationEndDate: DateTime.parse(json['reservation_end_date']),
      status: ReservationStatus.fromString(json['status']),
      unpaidAmount: NumExt.fromString(json['unpaid_amount']),
      notes: json['notes'] as String?,
      price: NumExt.fromString(json['price']),
      totalPrice: NumExt.fromString(json['total_price']),
    );
  }
}
