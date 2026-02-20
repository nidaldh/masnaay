import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/screens/expenses/models/expense_table_state.dart';
import 'package:mahaly/utils/expense_table_sorter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';
import 'package:easy_localization/easy_localization.dart';

/// Type definitions for better type safety
typedef SortCallback = void Function(ExpenseSortColumn column, bool ascending);

/// Configuration constants for the expense table
class _ExpenseTableConfig {
  static const Map<int, TableColumnWidth> columnWidths = {
    0: FlexColumnWidth(2.5), // Name
    1: FlexColumnWidth(1.5), // Category
    2: FlexColumnWidth(1.5), // Date
    3: FlexColumnWidth(1.5), // Total
    4: FlexColumnWidth(1.5), // Unpaid
    5: FlexColumnWidth(0.8), // Actions
  };
}

/// Reusable expense table component with sorting and pagination
class ExpenseTable extends StatefulWidget {
  final List<ExpenseModel> expenses;
  final int itemsPerPage;
  final Function(ExpenseSortColumn, bool)? onSortChanged;

  const ExpenseTable({
    super.key,
    required this.expenses,
    this.itemsPerPage = 10,
    this.onSortChanged,
  });

  @override
  State<ExpenseTable> createState() => _ExpenseTableState();
}

class _ExpenseTableState extends State<ExpenseTable> {
  late ExpenseTableState _tableState;
  List<ExpenseModel>? _cachedSortedExpenses;
  ExpenseSortColumn? _lastSortColumn;
  bool? _lastSortAscending;

  @override
  void initState() {
    super.initState();
    _initializeTableState();
  }

  void _initializeTableState() {
    _tableState = ExpenseTableState(
      expenses: widget.expenses,
      sortColumn: ExpenseSortColumn.date,
      sortAscending: false,
      currentPage: 1,
      itemsPerPage: widget.itemsPerPage,
    );
  }

  @override
  void didUpdateWidget(ExpenseTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expenses != widget.expenses) {
      _updateTableState(
        expenses: widget.expenses,
        currentPage: 1, // Reset to first page when data changes
      );
    }
  }

  void _updateTableState({
    List<ExpenseModel>? expenses,
    ExpenseSortColumn? sortColumn,
    bool? sortAscending,
    int? currentPage,
    int? itemsPerPage,
  }) {
    setState(() {
      _tableState = _tableState.copyWith(
        expenses: expenses,
        sortColumn: sortColumn,
        sortAscending: sortAscending,
        currentPage: currentPage,
        itemsPerPage: itemsPerPage,
      );

      // Clear cache when relevant properties change
      if (expenses != null || sortColumn != null || sortAscending != null) {
        _cachedSortedExpenses = null;
      }
    });
  }

  List<ExpenseModel> get _sortedExpenses {
    if (_cachedSortedExpenses == null ||
        _lastSortColumn != _tableState.sortColumn ||
        _lastSortAscending != _tableState.sortAscending) {
      _cachedSortedExpenses = ExpenseTableSorter.sortExpenses(
        _tableState.expenses,
        _tableState.sortColumn,
        _tableState.sortAscending,
      );

      _lastSortColumn = _tableState.sortColumn;
      _lastSortAscending = _tableState.sortAscending;
    }

    return _cachedSortedExpenses!;
  }

  void _handleSort(ExpenseSortColumn column) {
    final newAscending =
        _tableState.sortColumn == column ? !_tableState.sortAscending : false;

    _updateTableState(
      sortColumn: column,
      sortAscending: newAscending,
    );

    widget.onSortChanged?.call(column, newAscending);
  }

  void _handlePageChange(int newPage) {
    _updateTableState(currentPage: newPage);
  }

  void _handleItemsPerPageChange(int newItemsPerPage) {
    _updateTableState(
      itemsPerPage: newItemsPerPage,
      currentPage: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sortedExpenses = _sortedExpenses;
    final updatedState = _tableState.copyWith(expenses: sortedExpenses);

    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Column(
        children: [
          Expanded(
            child: _ExpenseTableContent(
              state: updatedState,
              onSort: _handleSort,
            ),
          ),
          if (_tableState.expenses.isNotEmpty)
            PaginationControls(
              currentPage: updatedState.currentPage - 1, // Convert to 0-based
              totalPages: updatedState.totalPages,
              onPageChanged: (newPage) =>
                  _handlePageChange(newPage + 1), // Convert back to 1-based
              rowsPerPage: updatedState.itemsPerPage,
              onRowsPerPageChanged: _handleItemsPerPageChange,
              totalItems: updatedState.expenses.length,
              currentItemsCount: updatedState.paginatedExpenses.length,
            ),
        ],
      ),
    );
  }
}

class _ExpenseTableContent extends StatelessWidget {
  final ExpenseTableState state;
  final Function(ExpenseSortColumn) onSort;

  const _ExpenseTableContent({
    required this.state,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Table(
          columnWidths: _ExpenseTableConfig.columnWidths,
          border: TableBorder.all(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          children: [
            _buildTableHeader(context, theme),
            ...state.paginatedExpenses
                .map((expense) => _buildTableRow(context, expense)),
          ],
        ),
      ),
    );
  }

  TableRow _buildTableHeader(BuildContext context, ThemeData theme) {
    return TableRow(
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Sizes.radius_8),
          topRight: Radius.circular(Sizes.radius_8),
        ),
      ),
      children: [
        _buildSortableHeaderCell(
            context,
            'expenseName'.tr().replaceAll(':', ''),
            ExpenseSortColumn.name),
        _buildSortableHeaderCell(
            context,
            'expenseCategoryLabel'.tr().replaceAll(':', ''),
            ExpenseSortColumn.category),
        _buildSortableHeaderCell(
            context,
            'date'.tr().replaceAll(':', ''),
            ExpenseSortColumn.date),
        _buildSortableHeaderCell(
            context,
            'expenseTotalLabel'.tr().replaceAll(':', ''),
            ExpenseSortColumn.total),
        _buildSortableHeaderCell(
            context, 'unpaid'.tr(), ExpenseSortColumn.unpaid),
        _buildHeaderCell(context, ''),
      ],
    );
  }

  TableRow _buildTableRow(BuildContext context, ExpenseModel expense) {
    return TableRow(
      decoration: const BoxDecoration(color: Colors.white),
      children: [
        _buildDataCell(context, expense.name, FontWeight.w600),
        _buildDataCell(context, expense.category),
        _buildDataCell(context, expense.date),
        _buildDataCell(context, numberFormatter.format(expense.total)),
        _buildUnpaidCell(context, expense),
        _buildActionCell(context, expense),
      ],
    );
  }

  Widget _buildSortableHeaderCell(
      BuildContext context, String text, ExpenseSortColumn column) {
    final theme = Theme.of(context);
    final isActive = state.sortColumn == column;
    final sortDirection = state.sortAscending ? 'ascending' : 'descending';

    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Semantics(
        button: true,
        label: '$text, sortable column',
        hint: isActive
            ? 'Currently sorted $sortDirection, tap to change sort order'
            : 'Tap to sort by $text',
        child: InkWell(
          onTap: () => onSort(column),
          borderRadius: BorderRadius.circular(Sizes.radius_4),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    text,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isActive ? theme.primaryColor : null,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isActive) ...[
                  SizedBox(width: Sizes.width_4),
                  Icon(
                    state.sortAscending
                        ? Icons.arrow_upward
                        : Icons.arrow_downward,
                    size: Sizes.iconSize_16,
                    color: theme.primaryColor,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(BuildContext context, String text) {
    final theme = Theme.of(context);
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Text(
          text,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildDataCell(BuildContext context, String text,
      [FontWeight weight = FontWeight.normal, Color? textColor]) {
    final theme = Theme.of(context);
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: weight,
            color: textColor,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildUnpaidCell(BuildContext context, ExpenseModel expense) {
    final unpaidAmount = expense.unpaidAmount;
    final hasUnpaidAmount = unpaidAmount != null && unpaidAmount > 0;

    return _buildDataCell(
      context,
      hasUnpaidAmount ? numberFormatter.format(unpaidAmount) : '-',
      FontWeight.normal,
      hasUnpaidAmount ? Colors.red : null,
    );
  }

  TableCell _buildActionCell(BuildContext context, ExpenseModel expense) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Center(
        child: IconButton(
          icon: Icon(Icons.info_outline,
              color: Colors.blue, size: Sizes.iconSize_20),
          onPressed: () => navigateTo('/expense-detail/${expense.id}'),
          tooltip: 'viewExpenseDetails'.tr(),
        ),
      ),
    );
  }
}
