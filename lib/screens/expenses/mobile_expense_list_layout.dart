import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/screens/expenses/components/expense_list_components.dart';
import 'package:mahaly/utils/sizes.dart';

/// Mobile-specific layout for the expense list screen
class MobileExpenseListLayout extends StatelessWidget {
  final ExpenseProvider expenseProvider;
  final Function(BuildContext, ExpenseProvider) showFilterBottomSheet;

  const MobileExpenseListLayout({
    super.key,
    required this.expenseProvider,
    required this.showFilterBottomSheet,
  });

  @override
  Widget build(BuildContext context) {
    if (expenseProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (expenseProvider.expenses.isEmpty) {
      return const EmptyStateWidget();
    }

    return Column(
      children: [
        // Summary card
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
          child: ExpenseSummaryCard(expenseProvider: expenseProvider),
        ),

        SizedBox(height: Sizes.height_10),

        // Expense list
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await expenseProvider.fetchExpenses();
            },
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.horizontal_16,
              ),
              itemCount: expenseProvider.expenses.length,
              itemBuilder: (context, index) {
                final expense = expenseProvider.expenses[index];
                return ExpenseListTile(
                  expense: expense,
                  onTap: () {
                    router.push('/expense-detail/${expense.id}');
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
