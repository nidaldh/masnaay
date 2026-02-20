import 'package:mahaly/models/reservation/reservation_status.dart';

class ReservationHistory {
  final dynamic id;
  final ReservationStatus? previousStatus;
  final ReservationStatus newStatus;
  final String userName;
  final String? changeReason;
  final DateTime createdAt;

  ReservationHistory({
    required this.id,
    this.previousStatus,
    required this.newStatus,
    required this.userName,
    this.changeReason,
    required this.createdAt,
  });

  factory ReservationHistory.fromJson(Map<String, dynamic> json) {
    return ReservationHistory(
      id: json['id'],
      previousStatus: json['previous_status'] != null
          ? ReservationStatus.fromString(json['previous_status'])
          : null,
      newStatus: ReservationStatus.fromString(json['new_status']),
      userName: json['user_name'],
      changeReason: json['change_reason'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
