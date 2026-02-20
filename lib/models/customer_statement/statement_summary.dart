// statement_summary.dart
class StatementSummary {
  final double totalOrders;
  final double totalPaid;
  final double currentBalance;
  final double pendingChecks;

  StatementSummary({
    required this.totalOrders,
    required this.totalPaid,
    required this.currentBalance,
    required this.pendingChecks,
  });

  factory StatementSummary.fromJson(Map<String, dynamic> json) {
    return StatementSummary(
      totalOrders: json['total_orders'].toDouble(),
      totalPaid: json['total_paid'].toDouble(),
      currentBalance: json['current_balance'].toDouble(),
      pendingChecks: json['pending_checks'].toDouble(),
    );
  }
}