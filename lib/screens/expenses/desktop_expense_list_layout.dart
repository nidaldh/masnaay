import 'package:flutter/material.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/screens/expenses/components/expense_list_components.dart';
import 'package:mahaly/screens/expenses/components/expense_table.dart';
import 'package:mahaly/screens/expenses/components/expense_filter_panel.dart';
import 'package:mahaly/screens/expenses/models/expense_table_state.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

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
  void _onSortChanged(ExpenseSortColumn column, bool ascending) {
    // Handle sort changes if needed for analytics or other purposes
    // The ExpenseTable component handles its own sorting internally
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left panel with filter options
        Expanded(
          flex: 1,
          child: ExpenseFilterPanel(
            expenseProvider: widget.expenseProvider,
            categories: widget.expenseProvider.categories,
          ),
        ),

        // Right panel with expenses content
        Expanded(
          flex: 3,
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
    final theme = Theme.of(context);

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
                'expense_list_title'.tr(),
                style: theme.textTheme.titleLarge,
              ),
              Text(
                '${widget.expenseProvider.expenses.length} ${'expense_count'.tr()}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),

          SizedBox(height: Sizes.height_16),

          // Expense table
          Expanded(
            child: ExpenseTable(
              expenses: widget.expenseProvider.expenses,
              onSortChanged: _onSortChanged,
            ),
          ),
        ],
      ),
    );
  }
}
