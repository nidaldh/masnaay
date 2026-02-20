import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:mahaly/screens/cash/cash_common_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'dart:math' as math;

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
  final VoidCallback? onExportExcel; // Added for Excel export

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
    this.onExportExcel, // Added for Excel export
  });

  @override
  State<DesktopCashLayout> createState() => _DesktopCashLayoutState();
}

class _DesktopCashLayoutState extends State<DesktopCashLayout> {
  int _currentPage = 0;
  int _rowsPerPage = 10;
  int _totalPages = 0;
  final List<int> _rowsPerPageOptions = [
    10,
    20,
    50,
    100
  ]; // Options for rows per page

  @override
  void initState() {
    super.initState();
    _calculateTotalPages();
  }

  @override
  void didUpdateWidget(DesktopCashLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.transactions.length != oldWidget.transactions.length) {
      _calculateTotalPages();
      if (_currentPage >= _totalPages && _totalPages > 0) {
        _currentPage = _totalPages - 1;
      } else if (_totalPages == 0) {
        _currentPage = 0;
      }
      if (_currentPage * _rowsPerPage >= widget.transactions.length &&
          widget.transactions.isNotEmpty) {
        _currentPage = 0;
      }
    }
  }

  void _calculateTotalPages() {
    setState(() {
      if (widget.transactions.isEmpty || _rowsPerPage <= 0) {
        _totalPages = 0;
      } else {
        _totalPages = (widget.transactions.length / _rowsPerPage).ceil();
      }
      if (_totalPages == 0 && widget.transactions.isNotEmpty) {
        _totalPages = 1;
      }
    });
  }

  void _onRowsPerPageChanged(int? newValue) {
    if (newValue != null && _rowsPerPageOptions.contains(newValue)) {
      setState(() {
        _rowsPerPage = newValue;
        _currentPage = 0; // Reset to first page
        _calculateTotalPages();
      });
    }
  }

  List<CashTransaction> get _paginatedTransactions {
    if (widget.transactions.isEmpty) {
      return [];
    }
    final int startIndex = _currentPage * _rowsPerPage;
    final int endIndex =
        math.min(startIndex + _rowsPerPage, widget.transactions.length);
    if (startIndex >= widget.transactions.length) {
      return [];
    }
    return widget.transactions.sublist(startIndex, endIndex);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(Sizes.paddingAll_32, Sizes.paddingAll_24,
              Sizes.paddingAll_32, Sizes.paddingAll_16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                offset: Offset(0, Sizes.offset_2),
                blurRadius: Sizes.blurRadius_5,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'cashier_report'.tr(),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'cashier_overview'.tr(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onExportExcel != null)
                    ElevatedButton.icon(
                      icon: Icon(Icons.download_for_offline_outlined),
                      label: Text('export_excel'.tr()),
                      onPressed: widget.onExportExcel,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                            horizontal: Sizes.paddingAll_20,
                            vertical: Sizes.paddingAll_12),
                        textStyle: theme.textTheme.labelLarge,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                      ),
                    ),
                  SizedBox(width: Sizes.width_16),
                  Card(
                    elevation: Sizes.elevation_1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_12),
                      side: BorderSide(
                        color: theme.dividerColor.withOpacity(0.3),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(Sizes.paddingAll_16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SizedBox(
                            width: Sizes.width_255,
                            child: DateDropdowns(
                              title: 'start_date'.tr(),
                              selectedDate: widget.startDate,
                              onDateChanged: widget.onStartDateChanged,
                              yearsInPast: 5,
                              yearsInFuture: 0,
                            ),
                          ),
                          SizedBox(width: Sizes.width_16),
                          SizedBox(
                            width: Sizes.width_255,
                            child: DateDropdowns(
                              title: 'end_date'.tr(),
                              selectedDate: widget.endDate,
                              onDateChanged: widget.onEndDateChanged,
                              yearsInPast: 5,
                              yearsInFuture: 0,
                            ),
                          ),
                          SizedBox(width: Sizes.width_16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: Text('refresh'.tr()),
                            onPressed: widget.onRefresh,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                horizontal: Sizes.paddingAll_16,
                                vertical: Sizes.paddingAll_12,
                              ),
                              textStyle: theme.textTheme.labelLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(Sizes.paddingAll_32,
                Sizes.paddingAll_24, Sizes.paddingAll_32, Sizes.paddingAll_32),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: Sizes.height_180,
                    child: Row(
                      children: [
                        Expanded(
                          child: FinancialCard(
                            title: 'cashier_income'.tr(),
                            amount: widget.income ?? 0,
                            icon: Icons.trending_up,
                            color: Colors.green,
                            subtitle: 'cashier_income_subtitle'.tr(),
                            iconBackgroundColor: Colors.green.withOpacity(0.1),
                          ),
                        ),
                        SizedBox(width: Sizes.width_24),
                        Expanded(
                          child: FinancialCard(
                            title: 'cashier_outcome'.tr(),
                            amount: widget.outcome?.abs() ?? 0,
                            icon: Icons.trending_down,
                            color: Colors.red.shade700,
                            subtitle: 'cashier_outcome_subtitle'.tr(),
                            iconBackgroundColor: Colors.red.withOpacity(0.1),
                          ),
                        ),
                        SizedBox(width: Sizes.width_24),
                        Expanded(
                          child: FinancialCard(
                            title: 'cashier_balance'.tr(),
                            amount: widget.totalCash ?? 0,
                            icon: Icons.account_balance_wallet,
                            color: theme.primaryColor,
                            subtitle: 'cashier_balance_subtitle'.tr(),
                            isHighlighted: true,
                            iconBackgroundColor:
                                theme.primaryColor.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Sizes.height_32),
                  Card(
                    elevation: Sizes.elevation_2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_24),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(Sizes.paddingAll_12),
                                decoration: BoxDecoration(
                                  color: theme.primaryColor.withOpacity(0.1),
                                  borderRadius:
                                      BorderRadius.circular(Sizes.radius_12),
                                ),
                                child: Icon(
                                  Icons.receipt_long,
                                  color: theme.primaryColor,
                                  size: Sizes.iconSize_24,
                                ),
                              ),
                              SizedBox(width: Sizes.width_16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'cashier_transactions'.tr(),
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    widget.transactions.isEmpty
                                        ? 'no_transactions_found'.tr()
                                        : 'showing_transactions_count'
                                            .tr(args: [
                                            (_paginatedTransactions.isEmpty &&
                                                    _currentPage > 0)
                                                ? '0'
                                                : (_paginatedTransactions
                                                        .length)
                                                    .toString(),
                                            widget.transactions.length
                                                .toString()
                                          ]),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (widget.transactions.isEmpty)
                          Padding(
                            padding:
                                EdgeInsets.only(bottom: Sizes.paddingAll_24),
                            child: const EmptyTransactionsView(),
                          )
                        else
                          Padding(
                            padding: EdgeInsets.fromLTRB(Sizes.paddingAll_24, 0,
                                Sizes.paddingAll_24, Sizes.paddingAll_24),
                            child: _buildTransactionTable(context),
                          ),
                        if (widget.transactions.isNotEmpty && _totalPages > 1)
                          _buildPaginationControls(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionTable(BuildContext context) {
    final theme = Theme.of(context);
    final currentTransactions = _paginatedTransactions;

    if (currentTransactions.isEmpty && _currentPage > 0 && _totalPages > 0) {
      return Center(
          child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Text('no_transactions_on_this_page'.tr(),
            style: theme.textTheme.bodyMedium),
      ));
    }

    if (currentTransactions.isEmpty && widget.transactions.isNotEmpty) {
      return Center(
          child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Text('loading_transactions_error'.tr(),
            style: theme.textTheme.bodyMedium),
      ));
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.grey.withOpacity(0.1),
          ),
          child: DataTable(
            headingRowColor: MaterialStateProperty.resolveWith(
              (states) => theme.primaryColor.withOpacity(0.05),
            ),
            dataRowMaxHeight: Sizes.height_64,
            dataRowMinHeight: Sizes.height_64,
            dividerThickness: Sizes.size_1,
            columnSpacing: Sizes.width_32,
            horizontalMargin: Sizes.width_16,
            headingRowHeight: Sizes.height_56,
            columns: [
              DataColumn(
                label: _buildColumnHeader(context, 'amount'.tr()),
                numeric: true,
              ),
              DataColumn(
                label: _buildColumnHeader(context, 'date'.tr()),
              ),
              DataColumn(
                label: _buildColumnHeader(context, 'details'.tr()),
              ),
              DataColumn(
                label: _buildColumnHeader(context, 'type'.tr()),
              ),
            ],
            rows: currentTransactions.map((transaction) {
              final transactionDetail = buildTransactionDetail(transaction);
              final formattedDate =
                  dateFormatter.format(transaction.createdAt.toLocal());
              final transactionColor = getTransactionTypeColor(transaction);
              final bool isPositive = transaction.amount > 0;

              return DataRow(
                cells: [
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPositive
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          color: transactionColor,
                          size: Sizes.iconSize_16,
                        ),
                        SizedBox(width: Sizes.width_8),
                        Text(
                          numberFormatter.format(transaction.amount.abs()),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: transactionColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DataCell(
                      Text(formattedDate, style: theme.textTheme.bodyMedium)),
                  DataCell(
                    Text(
                      transactionDetail,
                      style: theme.textTheme.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      if (transaction.orderId != null) {
                        navigateTo('/order/${transaction.orderId}');
                      } else if (transaction.contactId != null) {
                        navigateTo('/contact/${transaction.contactId}');
                      } else if (transaction.expenseId != null) {
                        navigateTo('/expense-detail/${transaction.expenseId}');
                      }
                    },
                  ),
                  DataCell(
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_8,
                          vertical: Sizes.paddingAll_4),
                      decoration: BoxDecoration(
                        color: transactionColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(Sizes.radius_4),
                      ),
                      child: Text(
                        getTransactionType(transaction),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: transactionColor),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildColumnHeader(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildPaginationControls(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_16, horizontal: Sizes.paddingAll_24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text('rows_per_page'.tr() + ": ",
                  style: theme.textTheme.bodySmall),
              SizedBox(width: Sizes.width_8),
              DropdownButton<int>(
                value: _rowsPerPage,
                items: _rowsPerPageOptions.map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text(value.toString(),
                        style: theme.textTheme.bodySmall),
                  );
                }).toList(),
                onChanged: _onRowsPerPageChanged,
                underline: Container(),
                // Remove underline
                style: theme.textTheme.bodySmall,
                iconSize: Sizes.iconSize_20,
                dropdownColor: theme.cardColor,
              ),
            ],
          ),
          Row(
            children: [
              Text(
                'page_info'.tr(args: [
                  (_currentPage + 1).toString(),
                  _totalPages.toString()
                ]),
                style: theme.textTheme.bodySmall,
              ),
              SizedBox(width: Sizes.width_16),
              IconButton(
                icon: const Icon(Icons.first_page),
                onPressed: _currentPage == 0
                    ? null
                    : () => setState(() => _currentPage = 0),
                tooltip: 'first_page'.tr(),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: _currentPage == 0
                    ? null
                    : () => setState(() => _currentPage--),
                tooltip: 'previous_page'.tr(),
              ),
              SizedBox(width: Sizes.width_16),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: _currentPage >= _totalPages - 1
                    ? null
                    : () => setState(() => _currentPage++),
                tooltip: 'next_page'.tr(),
              ),
              IconButton(
                icon: const Icon(Icons.last_page),
                onPressed: _currentPage >= _totalPages - 1
                    ? null
                    : () => setState(() => _currentPage = _totalPages - 1),
                tooltip: 'last_page'.tr(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
