import 'package:flutter/material.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:mahaly/screens/cash/components/desktop_cash_layout_manager.dart';

class DesktopCashLayout extends StatefulWidget {
  final bool isLoading;
  final List<CashTransaction> transactions;
  final double? totalCash;
  final double? income;
  final double? outcome;
  final String? errorMessage;
  final DateTime? startDate;
  final DateTime? endDate;
  final ValueChanged<DateTime?> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;
  final VoidCallback onRefresh;
  final VoidCallback? onExportExcel;

  const DesktopCashLayout({
    super.key,
    required this.isLoading,
    required this.transactions,
    required this.totalCash,
    required this.income,
    required this.outcome,
    required this.errorMessage,
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onRefresh,
    this.onExportExcel,
  });

  @override
  State<DesktopCashLayout> createState() => _DesktopCashLayoutState();
}

class _DesktopCashLayoutState extends State<DesktopCashLayout> {
  @override
  Widget build(BuildContext context) {
    return DesktopCashLayoutManager(
      isLoading: widget.isLoading,
      transactions: widget.transactions,
      totalCash: widget.totalCash,
      income: widget.income,
      outcome: widget.outcome,
      errorMessage: widget.errorMessage,
      startDate: widget.startDate,
      endDate: widget.endDate,
      onStartDateChanged: widget.onStartDateChanged,
      onEndDateChanged: widget.onEndDateChanged,
      onRefresh: widget.onRefresh,
      onExportExcel: widget.onExportExcel,
    );
  }
}
