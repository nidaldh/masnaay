import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:mahaly/screens/cash/cash_common_widgets.dart';
import 'package:mahaly/screens/cash/components/cash_analytics_components.dart';
import 'package:mahaly/screens/cash/components/cash_transaction_table.dart';
import 'package:mahaly/screens/cash/components/cash_filters.dart';
import 'package:mahaly/screens/cash/components/cash_header.dart';
import 'package:mahaly/screens/cash/components/cash_summary.dart';
import 'package:easy_localization/easy_localization.dart';

/// Main desktop cash layout that orchestrates all components
class DesktopCashLayoutManager extends StatefulWidget {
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

  const DesktopCashLayoutManager({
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
  State<DesktopCashLayoutManager> createState() =>
      _DesktopCashLayoutManagerState();
}

class _DesktopCashLayoutManagerState extends State<DesktopCashLayoutManager> {
  CashFilterState _filterState = CashFilterState();

  List<CashTransaction> get _filteredTransactions {
    return CashTransactionFilter.applyFilters(
        widget.transactions, _filterState);
  }

  void _onFilterChanged(CashFilterState newState) {
    setState(() {
      _filterState = newState;
    });
  }

  void _onTransactionTap(CashTransaction transaction) {
    // Handle transaction tap - could show details dialog
    // For now, we'll just show a simple dialog
    if (transaction.orderId != null) {
      navigateTo('/order/${transaction.orderId}');
    } else if (transaction.contactId != null) {
      navigateTo('/contact/${transaction.contactId}');
    } else if (transaction.expenseId != null) {
      navigateTo('/expense-detail/${transaction.expenseId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const CashLoadingWidget();
    }

    if (widget.errorMessage != null) {
      return CashErrorWidget(
        errorMessage: widget.errorMessage!,
        onRefresh: widget.onRefresh,
      );
    }

    return Column(
      children: [
        CashCompleteHeaderWidget(
          title: 'cashier_report'.tr(),
          subtitle: 'cashier_overview'.tr(),
          startDate: widget.startDate,
          endDate: widget.endDate,
          onStartDateChanged: widget.onStartDateChanged,
          onEndDateChanged: widget.onEndDateChanged,
          onRefresh: widget.onRefresh,
          onExportExcel: widget.onExportExcel,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                CashDashboardSummaryWidget(
                  income: widget.income,
                  outcome: widget.outcome,
                  totalCash: widget.totalCash,
                  transactionTypeAnalytics: TransactionTypeAnalyticsWidget(
                    transactions: _filterState.hasActiveFilters
                        ? _filteredTransactions
                        : widget.transactions,
                    showFilteredData: _filterState.hasActiveFilters,
                  ),
                  contactAnalytics: ContactAnalyticsWidget(
                    transactions: _filterState.hasActiveFilters
                        ? _filteredTransactions
                        : widget.transactions,
                    showFilteredData: _filterState.hasActiveFilters,
                  ),
                ),
                _buildTransactionsSection(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsSection(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Sizes.paddingAll_32,
        0,
        Sizes.paddingAll_32,
        Sizes.paddingAll_32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTransactionCard(context),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(BuildContext context) {
    return Card(
      elevation: Sizes.elevation_2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TransactionTableHeader(
            title: 'recent_transactions'.tr(),
            subtitle: '${widget.transactions.length} ${'transactions'.tr()}',
          ),
          CashFiltersWidget(
            transactions: widget.transactions,
            filterState: _filterState,
            onFilterChanged: _onFilterChanged,
          ),
          if (_filterState.hasActiveFilters)
            FilteredTotalsWidget(
              filteredTransactions: _filteredTransactions,
              totalTransactionsCount: widget.transactions.length,
              onClearFilters: () => _onFilterChanged(CashFilterState()),
            ),
          if (_filteredTransactions.isEmpty)
            Padding(
              padding: EdgeInsets.only(bottom: Sizes.paddingAll_24),
              child: const EmptyTransactionsView(),
            )
          else
            Padding(
              padding: EdgeInsets.fromLTRB(Sizes.paddingAll_24, 0,
                  Sizes.paddingAll_24, Sizes.paddingAll_24),
              child: CashTransactionTable(
                transactions: _filteredTransactions,
                onTransactionTap: _onTransactionTap,
              ),
            ),
        ],
      ),
    );
  }
}
