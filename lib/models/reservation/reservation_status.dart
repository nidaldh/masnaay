import 'package:flutter/material.dart';

enum ReservationStatus {
  active('active'),
  completed('completed'),
  cancelled('cancelled'),
  withCustomer('with_customer');

  final String code;
  const ReservationStatus(this.code);
  String toDisplayString() {
    switch (this) {
      case ReservationStatus.active:
        return 'نشط';
      case ReservationStatus.completed:
        return 'مكتمل';
      case ReservationStatus.cancelled:
        return 'ملغي';
      case ReservationStatus.withCustomer:
        return 'مع العميل';
    }
  }

  static ReservationStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return ReservationStatus.active;
      case 'completed':
        return ReservationStatus.completed;
      case 'cancelled':
        return ReservationStatus.cancelled;
      case 'with_customer':
        return ReservationStatus.withCustomer;
      default:
        throw ArgumentError('Invalid status: $status');
    }
  }

  Color getStatusColor() {
    switch (this) {
      case ReservationStatus.active:
        return Colors.green;
      case ReservationStatus.completed:
        return Colors.blue;
      case ReservationStatus.cancelled:
        return Colors.red;
      case ReservationStatus.withCustomer:
        return Colors.orange;
    }
  }

  static List<ReservationStatus> get allStatuses => [
        ReservationStatus.active,
        ReservationStatus.completed,
        ReservationStatus.cancelled,
        ReservationStatus.withCustomer,
      ];
}
