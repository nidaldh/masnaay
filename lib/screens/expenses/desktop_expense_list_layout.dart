import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/screens/expenses/components/expense_list_components.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

/// Enum to define the sortable columns in the expense table
enum ExpenseSortColumn {
  name,
  category,
  date,
  total,
  unpaid,
}

/// Desktop-specific layout for the expense list screen
class DesktopExpenseListLayout extends StatefulWidget {
  final ExpenseProvider expenseProvider;

  const DesktopExpenseListLayout({
    super.key,
    required this.expenseProvider,
  });

  @override
  State<DesktopExpenseListLayout> createState() =>
      _DesktopExpenseListLayoutState();
}

class _DesktopExpenseListLayoutState extends State<DesktopExpenseListLayout> {
  // Sorting state
  ExpenseSortColumn _sortColumn = ExpenseSortColumn.date;
  bool _sortAscending = false;

  // Filter state - moved to widget state to persist across rebuilds
  DateTimeRange? _selectedDateRange;
  String? _selectedCategory;
  bool? _isPaid;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left panel with filter options - Always shown
        SizedBox(
          width: 280,
          child: Card(
            margin: EdgeInsets.all(Sizes.paddingAll_16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: _buildFilterPanel(context),
            ),
          ),
        ),

        // Right panel with expenses content
        Expanded(
          child: widget.expenseProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : widget.expenseProvider.expenses.isEmpty
                  ? const EmptyStateWidget()
                  : _buildExpensesContent(context),
        ),
      ],
    );
  }

  Widget _buildExpensesContent(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        children: [
          // Summary card
          ExpenseSummaryCard(expenseProvider: widget.expenseProvider),

          SizedBox(height: Sizes.height_16),

          // Title and count
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'قائمة المصاريف',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                '${widget.expenseProvider.expenses.length} مصروف',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),

          SizedBox(height: Sizes.height_16),

          // Expense table
          Expanded(
            child: _buildExpensesTable(context),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesTable(BuildContext context) {
    final theme = Theme.of(context);

    // Sort the expenses list based on current sort column and direction
    final sortedExpenses = _getSortedExpenses();

    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(2.5), // Name
              1: FlexColumnWidth(1.5), // Category
              2: FlexColumnWidth(1.5), // Date
              3: FlexColumnWidth(1.5), // Total
              4: FlexColumnWidth(1.5), // Unpaid
              5: FlexColumnWidth(0.8), // Actions
            },
            border: TableBorder.all(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            children: [
              // Table header with sortable columns
              TableRow(
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Sizes.radius_8),
                    topRight: Radius.circular(Sizes.radius_8),
                  ),
                ),
                children: [
                  _buildSortableHeaderCell(
                    context,
                    'الاسم',
                    ExpenseSortColumn.name,
                  ),
                  _buildSortableHeaderCell(
                    context,
                    'الفئة',
                    ExpenseSortColumn.category,
                  ),
                  _buildSortableHeaderCell(
                    context,
                    'التاريخ',
                    ExpenseSortColumn.date,
                  ),
                  _buildSortableHeaderCell(
                    context,
                    'المجموع',
                    ExpenseSortColumn.total,
                  ),
                  _buildSortableHeaderCell(
                    context,
                    'غير المدفوع',
                    ExpenseSortColumn.unpaid,
                  ),
                  _buildHeaderCell(context, ''),
                ],
              ),

              // Table rows with sorted data
              for (final expense in sortedExpenses)
                TableRow(
                  decoration: BoxDecoration(
                    color: Colors.white,
                  ),
                  children: [
                    _buildDataCell(context, expense.name, FontWeight.w600),
                    _buildDataCell(context, expense.category),
                    _buildDataCell(context, expense.date),
                    _buildDataCell(
                        context, numberFormatter.format(expense.total)),
                    _buildDataCell(
                      context,
                      (expense.unpaidAmount ?? 0) > 0
                          ? numberFormatter.format(expense.unpaidAmount)
                          : '-',
                      FontWeight.normal,
                      (expense.unpaidAmount ?? 0) > 0 ? Colors.red : null,
                    ),
                    TableCell(
                      verticalAlignment: TableCellVerticalAlignment.middle,
                      child: Center(
                        child: IconButton(
                          icon: const Icon(Icons.info_outline,
                              color: Colors.blue),
                          onPressed: () {
                            router.push('/expense-detail/${expense.id}');
                          },
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortableHeaderCell(
    BuildContext context,
    String text,
    ExpenseSortColumn column,
  ) {
    final isActive = _sortColumn == column;

    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: InkWell(
        onTap: () => _updateSort(column),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: Sizes.textSize_14,
                  color: isActive ? Theme.of(context).primaryColor : null,
                ),
              ),
              if (isActive)
                Icon(
                  _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                  size: Sizes.iconSize_16,
                  color: Theme.of(context).primaryColor,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Update sort column and direction
  void _updateSort(ExpenseSortColumn column) {
    setState(() {
      if (_sortColumn == column) {
        // If already sorting by this column, toggle direction
        _sortAscending = !_sortAscending;
      } else {
        // Otherwise, sort by the new column in descending order by default
        _sortColumn = column;
        _sortAscending = false;
      }
    });
  }

  // Get the sorted list of expenses based on current sort settings
  List<dynamic> _getSortedExpenses() {
    final expenses = List.of(widget.expenseProvider.expenses);

    expenses.sort((a, b) {
      var comparison = 0;

      // Compare based on selected column
      switch (_sortColumn) {
        case ExpenseSortColumn.name:
          comparison = a.name.compareTo(b.name);
          break;
        case ExpenseSortColumn.category:
          comparison = a.category.compareTo(b.category);
          break;
        case ExpenseSortColumn.date:
          // Assuming date is stored as a string in a format that allows lexicographical sorting
          // If it's a DateTime object, you'd use DateTime comparison instead
          comparison = a.date.compareTo(b.date);
          break;
        case ExpenseSortColumn.total:
          comparison = a.total.compareTo(b.total);
          break;
        case ExpenseSortColumn.unpaid:
          final aUnpaid = a.unpaidAmount ?? 0;
          final bUnpaid = b.unpaidAmount ?? 0;
          comparison = aUnpaid.compareTo(bUnpaid);
          break;
      }

      // Reverse if sorting in descending order
      return _sortAscending ? comparison : -comparison;
    });

    return expenses;
  }

  Widget _buildHeaderCell(BuildContext context, String text) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: Sizes.textSize_14,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildDataCell(
    BuildContext context,
    String text, [
    FontWeight weight = FontWeight.normal,
    Color? textColor,
  ]) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Text(
          text,
          style: TextStyle(
            fontSize: Sizes.textSize_14,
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

  Widget _buildFilterPanel(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تصفية المصاريف',
          style: Theme.of(context).textTheme.titleLarge,
        ),

        SizedBox(height: Sizes.height_20),

        // Date Range
        Text(
          'التاريخ',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: Sizes.height_8),
        OutlinedButton(
          onPressed: () async {
            final DateTimeRange? picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2024),
              lastDate: DateTime.now(),
            );
            if (picked != null) {
              setState(() {
                _selectedDateRange = picked;
              });
            }
          },
          child: Text(
            _selectedDateRange == null
                ? 'اختر تاريخ'
                : '${dateFormatter.format(_selectedDateRange!.start)}'
                    ' - '
                    '${dateFormatter.format(_selectedDateRange!.end)}',
          ),
        ),

        SizedBox(height: Sizes.height_16),

        // Category
        Text(
          'الفئة',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: Sizes.height_8),
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          hint: const Text('اختر فئة'),
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: widget.expenseProvider.categories.map((String category) {
            return DropdownMenuItem<String>(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedCategory = newValue;
            });
          },
        ),

        SizedBox(height: Sizes.height_16),

        // Paid or Unpaid
        Text(
          'حالة الدفع',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: Sizes.height_8),
        DropdownButtonFormField<bool>(
          value: _isPaid,
          hint: const Text('اختر الحالة'),
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem<bool>(
              value: true,
              child: Text('مدفوع'),
            ),
            DropdownMenuItem<bool>(
              value: false,
              child: Text('غير مدفوع'),
            ),
          ],
          onChanged: (bool? newValue) {
            setState(() {
              _isPaid = newValue;
            });
          },
        ),

        SizedBox(height: Sizes.height_30),

        // Apply filter button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              widget.expenseProvider.fetchExpenses(
                dateRange: _selectedDateRange,
                category: _selectedCategory,
                isPaid: _isPaid,
              );
            },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.vertical_16),
            ),
            child: const Text('تطبيق الفلاتر'),
          ),
        ),

        SizedBox(height: Sizes.height_10),

        // Reset filters button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              setState(() {
                _selectedDateRange = null;
                _selectedCategory = null;
                _isPaid = null;
              });
              widget.expenseProvider.fetchExpenses();
            },
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.vertical_16),
            ),
            child: const Text('إعادة ضبط'),
          ),
        ),
      ],
    );
  }
}
