import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

/// A card that displays expense summary information (total and unpaid amounts).
class ExpenseSummaryCard extends StatelessWidget {
  final ExpenseProvider expenseProvider;

  const ExpenseSummaryCard({
    super.key,
    required this.expenseProvider,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Total
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المجموع',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: Sizes.textSize_14,
                  ),
                ),
                SizedBox(height: Sizes.height_5),
                Text(
                  numberFormatter.format(expenseProvider.totalAmount),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                ),
              ],
            ),
            // Unpaid
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'غير المدفوع',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: Sizes.textSize_14,
                  ),
                ),
                SizedBox(height: Sizes.height_5),
                Text(
                  numberFormatter.format(expenseProvider.unpaidAmount),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A custom ListTile for each expense with improved layout & styling.
class ExpenseListTile extends StatelessWidget {
  final dynamic expense; // Replace 'dynamic' with your actual Expense model
  final VoidCallback onTap;

  const ExpenseListTile({
    super.key,
    required this.expense,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUnpaid = (expense.unpaidAmount ?? 0) > 0;

    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: EdgeInsets.symmetric(
          horizontal: Sizes.horizontal_16,
          vertical: Sizes.height_5,
        ),

        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                expense.name,
                style: TextStyle(
                  fontSize: Sizes.textSize_12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isUnpaid) const UnpaidChip(),
          ],
        ),

        // Subtitle: Category, Date, and Amounts
        subtitle: Padding(
          padding: EdgeInsets.only(top: Sizes.paddingAll_8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SubtitleLine(
                label: 'الفئة',
                value: expense.category,
              ),
              SubtitleLine(
                label: 'التاريخ',
                value: expense.date,
              ),
              SubtitleLine(
                label: 'المجموع',
                value: numberFormatter.format(expense.total),
              ),
              if (isUnpaid)
                SubtitleLine(
                  label: 'المبلغ غير المدفوع',
                  value: numberFormatter.format(expense.unpaidAmount),
                  valueColor: Colors.red,
                ),
            ],
          ),
        ),

        // Trailing Icon
        trailing: IconButton(
          icon: const Icon(Icons.info_outline, color: Colors.blue),
          onPressed: onTap,
        ),
      ),
    );
  }
}

class SubtitleLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const SubtitleLine({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: Sizes.textSize_14,
      color: valueColor,
    );
    return Padding(
      padding: EdgeInsets.only(top: Sizes.height_5),
      child: RichText(
        text: TextSpan(
          text: '$label: ',
          style: DefaultTextStyle.of(context).style.copyWith(
                fontSize: Sizes.textSize_14,
                fontWeight: FontWeight.w500,
              ),
          children: [
            TextSpan(
              text: value,
              style: textStyle.copyWith(fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }
}

class UnpaidChip extends StatelessWidget {
  const UnpaidChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: const Text('غير مدفوع'),
      backgroundColor: Colors.red.withOpacity(0.1),
      labelStyle: const TextStyle(color: Colors.red),
      avatar: const Icon(Icons.warning, size: 18, color: Colors.red),
    );
  }
}

/// Widget to display when no expenses are found
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: Sizes.iconSize_100,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: Sizes.height_20),
            Text(
              'لا توجد مصاريف',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            SizedBox(height: Sizes.height_10),
            Text(
              'أضف مصاريف جديدة لبدء تتبع نفقاتك.',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Colors.grey.shade600,
                  ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_20),
            ElevatedButton(
              onPressed: () {
                router.push('/expense/add');
              },
              child: const Text('إضافة مصاريف'),
            ),
          ],
        ),
      ),
    );
  }
}
