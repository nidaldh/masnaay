import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/utils/date_range_validator.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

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

    // Check if any filters are applied
    final bool hasFilters = expenseProvider.currentDateRange != null ||
        expenseProvider.currentCategory != null ||
        expenseProvider.currentIsPaid != null;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Total
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'total'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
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
                      'unpaid_chip_label'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: Sizes.height_5),
                    Text(
                      numberFormatter.format(expenseProvider.unpaidAmount),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Show filter indicator if filters are applied
          if (hasFilters)
            FilterIndicator(
              dateRange: expenseProvider.currentDateRange,
              category: expenseProvider.currentCategory,
              isPaid: expenseProvider.currentIsPaid,
            ),
        ],
      ),
    );
  }
}

/// A custom ListTile for each expense with improved layout & styling.
class ExpenseListTile extends StatelessWidget {
  final ExpenseModel
      expense; // Replace 'dynamic' with your actual Expense model
  final VoidCallback onTap;

  const ExpenseListTile({
    super.key,
    required this.expense,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                style: theme.textTheme.titleMedium?.copyWith(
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
                label: 'expense_category_label'.tr().replaceAll(':', ''),
                value: expense.category,
              ),
              SubtitleLine(
                label: 'expense_date_label'.tr().replaceAll(':', ''),
                value: expense.date,
              ),
              SubtitleLine(
                label: 'expense_total_label'.tr().replaceAll(':', ''),
                value: numberFormatter.format(expense.total),
              ),
              if (isUnpaid)
                SubtitleLine(
                  label: 'remaining_amount_label'.tr().replaceAll(':', ''),
                  value: numberFormatter.format(expense.unpaidAmount),
                  valueColor: theme.colorScheme.error,
                ),
            ],
          ),
        ),

        // Trailing Icon
        trailing: IconButton(
          icon: Icon(
            Icons.info_outline,
            color: Colors.blue,
            size: Sizes.iconSize_20,
          ),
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
    final theme = Theme.of(context);
    final textStyle = theme.textTheme.bodyMedium?.copyWith(
      color: valueColor,
    );
    return Padding(
      padding: EdgeInsets.only(top: Sizes.height_5),
      child: RichText(
        text: TextSpan(
          text: '$label: ',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          children: [
            TextSpan(
              text: value,
              style: textStyle?.copyWith(fontWeight: FontWeight.w400),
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
    final theme = Theme.of(context);

    return Chip(
      label: Text(
        'unpaid_chip_label'.tr(),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
      backgroundColor: theme.colorScheme.error.withValues(alpha: 0.04),
      avatar: Icon(
        Icons.warning,
        size: Sizes.iconSize_18,
        color: theme.colorScheme.error,
      ),
    );
  }
}

/// Widget to display active filters in a compact format
class FilterIndicator extends StatelessWidget {
  final DateTimeRange? dateRange;
  final String? category;
  final bool? isPaid;

  const FilterIndicator({
    super.key,
    this.dateRange,
    this.category,
    this.isPaid,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.vertical_8,
      ),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(Sizes.radius_10),
          bottomRight: Radius.circular(Sizes.radius_10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'filter_by'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: Sizes.height_4),
          Wrap(
            spacing: Sizes.width_8,
            runSpacing: Sizes.height_4,
            children: [
              // Date filter chip
              if (dateRange != null)
                _buildFilterChip(
                  context,
                  icon: Icons.calendar_today,
                  label: DateRangeValidator.getDateRangeDisplayText(
                      dateRange!.start, dateRange!.end),
                ),

              // Category filter chip
              if (category != null)
                _buildFilterChip(
                  context,
                  icon: Icons.category,
                  label: category!,
                ),

              // Payment status filter chip
              if (isPaid != null)
                _buildFilterChip(
                  context,
                  icon: Icons.payment,
                  label: isPaid! ? 'paid_status'.tr() : 'unpaid_status'.tr(),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    final theme = Theme.of(context);

    return Chip(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      avatar: Icon(
        icon,
        size: Sizes.iconSize_16,
        color: theme.primaryColor,
      ),
      label: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.primaryColor,
        ),
      ),
      backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
        side: BorderSide(
          color: theme.primaryColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: Sizes.iconSize_100,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.16),
            ),
            SizedBox(height: Sizes.height_20),
            Text(
              'no_expenses_message'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.27),
              ),
            ),
            SizedBox(height: Sizes.height_10),
            Text(
              'add_expenses_hint'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.27),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_20),
            ElevatedButton(
              onPressed: () {
                navigateTo('/expense/add');
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_24,
                  vertical: Sizes.vertical_12,
                ),
              ),
              child: Text(
                'add_expenses_button'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
