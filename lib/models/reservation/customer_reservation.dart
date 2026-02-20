import 'package:intl/intl.dart';
import 'package:mahaly/models/reservation/reservation_status.dart';
import 'package:mahaly/utils/number_formatter.dart';

class CustomerReservation {
  final int id;
  final dynamic productId;
  final String productName;
  final num quantity;
  final num totalPrice;
  final num unpaidAmount;
  final DateTime? reservationStartDate;
  final DateTime? reservationEndDate;
  final ReservationStatus status;

  CustomerReservation({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.totalPrice,
    required this.unpaidAmount,
    this.reservationStartDate,
    this.reservationEndDate,
    required this.status,
  });

  factory CustomerReservation.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String? dateString) {
      if (dateString == null || dateString.isEmpty) {
        return null;
      }
      try {
        // Adjust format if needed based on actual API response
        return DateFormat('yyyy-MM-dd').parse(dateString);
      } catch (e) {
        print('Error parsing date: $dateString, Error: $e');
        return null;
      }
    }

    return CustomerReservation(
      id: json['id'],
      productId: json['product_id'],
      productName: json['product_name'] ?? 'N/A',
      quantity: json['quantity'] ?? 0,
      totalPrice: NumExt.fromString(json['total_price']),
      unpaidAmount: NumExt.fromString(json['unpaid_amount']),
      reservationStartDate: parseDate(json['reservation_start_date']),
      reservationEndDate: parseDate(json['reservation_end_date']),
      status: ReservationStatus.fromString(json['status']),
    );
  }

  static List<CustomerReservation> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => CustomerReservation.fromJson(json)).toList();
  }
}
