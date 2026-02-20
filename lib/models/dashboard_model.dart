// lib/models/dashboard_model.dart
class DashboardModel {
  final num? totalCash;
  final num? totalCustomerDebt;
  final num? totalVendorDebt;
  final num? totalPayableChecks;
  final num? totalReceivableChecks;
  final num? totalUnpaidExpenses;

  DashboardModel({
    required this.totalCash,
    required this.totalCustomerDebt,
    required this.totalVendorDebt,
    required this.totalPayableChecks,
    required this.totalReceivableChecks,
    required this.totalUnpaidExpenses,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      totalCash: (json['total_cash']),
      totalCustomerDebt: (json['total_customer_debt']),
      totalVendorDebt: (json['total_vendor_debt']),
      totalPayableChecks: (json['total_payable_checks']),
      totalReceivableChecks: (json['total_receivable_checks']),
      totalUnpaidExpenses: (json['total_unpaid_expenses']),
    );
  }
}
