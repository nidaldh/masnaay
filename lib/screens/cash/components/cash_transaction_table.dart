import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:mahaly/screens/cash/cash_common_widgets.dart'
    hide getTransactionTypeColor;
import 'package:mahaly/screens/cash/components/cash_analytics_components.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:math' as math;
import 'package:mahaly/widgets/common/pagination_controls.dart';

/// Widget for displaying cash transaction table with pagination
class CashTransactionTable extends StatefulWidget {
  final List<CashTransaction> transactions;
  final int initialRowsPerPage;
  final Function(CashTransaction)? onTransactionTap;

  const CashTransactionTable({
    super.key,
    required this.transactions,
    this.initialRowsPerPage = 10,
    this.onTransactionTap,
  });

  @override
  State<CashTransactionTable> createState() => _CashTransactionTableState();
}

class _CashTransactionTableState extends State<CashTransactionTable> {
  int _currentPage = 0;
  int _rowsPerPage = 10;
  int _totalPages = 0;

  @override
  void initState() {
    super.initState();
    _rowsPerPage = widget.initialRowsPerPage;
    _calculateTotalPages();
  }

  @override
  void didUpdateWidget(CashTransactionTable oldWidget) {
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
    if (newValue != null &&
        PaginationControls.defaultRowsPerPageOptions.contains(newValue)) {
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
    if (widget.transactions.isEmpty) {
      return const EmptyTransactionsView();
    }

    return Column(
      children: [
        _buildTransactionTable(context),
        if (_totalPages > 1)
          PaginationControls(
            currentPage: _currentPage,
            totalPages: _totalPages,
            onPageChanged: (page) {
              setState(() {
                _currentPage = page;
              });
            },
            rowsPerPage: _rowsPerPage,
            onRowsPerPageChanged: _onRowsPerPageChanged,
            totalItems: widget.transactions.length,
            currentItemsCount: _paginatedTransactions.length,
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
          child: Text(
            'no_transactions_on_this_page'.tr(),
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    if (currentTransactions.isEmpty && widget.transactions.isNotEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Text(
            'loading_transactions_error'.tr(),
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: theme.dividerColor.withOpacity(0.2)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: theme.dividerColor.withOpacity(0.1),
          ),
          child: DataTable(
            headingRowColor: WidgetStateProperty.resolveWith(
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
                // onSelectChanged: widget.onTransactionTap != null
                //     ? (_) => widget.onTransactionTap!(transaction)
                //     : null,
                cells: [
                  DataCell(
                    Text(
                      '${isPositive ? '+' : ''}${numberFormatter.format(transaction.amount)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isPositive ? Colors.green[700] : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      formattedDate,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: transactionColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: Sizes.width_8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              if (widget.onTransactionTap != null) {
                                widget.onTransactionTap!(transaction);
                              }
                            },
                            child: Text(
                              transactionDetail,
                              style: theme.textTheme.bodyMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingAll_8,
                        vertical: Sizes.paddingAll_4,
                      ),
                      decoration: BoxDecoration(
                        color: transactionColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(Sizes.radius_4),
                      ),
                      child: Text(
                        CashAnalyticsComponents.getTransactionTypeLabel(
                            transaction),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: transactionColor,
                          fontWeight: FontWeight.w500,
                        ),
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
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_12, horizontal: Sizes.paddingAll_16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.dividerColor)),
        ),
        child: Text(text, style: theme.textTheme.labelLarge),
      ),
    );
  }
}

/// Transaction table header widget
class TransactionTableHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const TransactionTableHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_24),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            decoration: BoxDecoration(
              color: theme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Sizes.radius_12),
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
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
