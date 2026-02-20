// statement_summary.dart
import 'package:mahaly/utils/number_formatter.dart';

class StatementSummary {
  // final num totalOrders;
  final num totalPaid;
  final num currentBalance;
  final num initialBalance;
  final num pendingChecks;

  StatementSummary({
    // required this.totalOrders,
    required this.totalPaid,
    required this.currentBalance,
    required this.pendingChecks,
    required this.initialBalance,
  });

  factory StatementSummary.fromJson(Map<String, dynamic> json) {
    return StatementSummary(
      // totalOrders: json['total_orders'].toDouble(),
      // totalOrders: NumExt.fromString(json['total_orders'].toString()),
      totalPaid: NumExt.fromString(json['total_paid'].toString()),
      currentBalance: NumExt.fromString(json['current_balance'].toString()),
      pendingChecks: NumExt.fromString(json['pending_checks'].toString()),
      initialBalance: NumExt.fromString(json['initial_balance'].toString()),
    );
  }
}
