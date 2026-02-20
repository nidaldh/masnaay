import 'package:flutter/material.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:easy_localization/easy_localization.dart';

/// Filter panel for expense list with date range, category, and payment status filters
class ExpenseFilterPanel extends StatefulWidget {
  final ExpenseProvider expenseProvider;
  final List<String> categories;

  const ExpenseFilterPanel({
    super.key,
    required this.expenseProvider,
    required this.categories,
  });

  @override
  State<ExpenseFilterPanel> createState() => _ExpenseFilterPanelState();
}

class _ExpenseFilterPanelState extends State<ExpenseFilterPanel> {
  DateTime? _stagedStartDate;
  DateTime? _stagedEndDate;
  String? _selectedCategory;
  bool? _isPaid;

  @override
  void initState() {
    super.initState();
    _initializeFilters();
  }

  void _initializeFilters() {
    final now = DateTime.now();
    _stagedStartDate = DateTime(now.year, now.month, 1);
    _stagedEndDate = DateTime(now.year, now.month + 1, 0);

    // Apply initial filters
    Future.microtask(() {
      if (mounted) {
        _applyFilters();
      }
    });
  }

  void _applyFilters() {
    widget.expenseProvider.fetchExpenses(
      dateRange: (_stagedStartDate != null && _stagedEndDate != null)
          ? DateTimeRange(start: _stagedStartDate!, end: _stagedEndDate!)
          : null,
      category: _selectedCategory,
      isPaid: _isPaid,
    );
  }

  void _resetFilters() {
    setState(() {
      _stagedStartDate = null;
      _stagedEndDate = null;
      _selectedCategory = null;
      _isPaid = null;
    });
    widget.expenseProvider.fetchExpenses();
  }

  bool get _hasDateError =>
      _stagedStartDate != null &&
      _stagedEndDate != null &&
      _stagedStartDate!.isAfter(_stagedEndDate!);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'filter_expenses'.tr(),
              style: theme.textTheme.titleLarge,
            ),
            SizedBox(height: Sizes.height_20),
            _buildDateRangeSection(context, theme),
            SizedBox(height: Sizes.height_16),
            _buildCategorySection(context, theme),
            SizedBox(height: Sizes.height_16),
            _buildPaymentStatusSection(context, theme),
            SizedBox(height: Sizes.height_30),
            _buildActionButtons(context, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeSection(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('date_label'.tr(), style: theme.textTheme.titleMedium),
        SizedBox(height: Sizes.height_8),
        DateDropdowns(
          title: 'start_date'.tr(),
          selectedDate: _stagedStartDate,
          onDateChanged: (date) => setState(() => _stagedStartDate = date),
        ),
        SizedBox(height: Sizes.height_8),
        DateDropdowns(
          title: 'end_date'.tr(),
          selectedDate: _stagedEndDate,
          onDateChanged: (date) => setState(() => _stagedEndDate = date),
        ),
        if (_hasDateError)
          Padding(
            padding: EdgeInsets.only(top: Sizes.height_8),
            child: Text(
              'start_date_must_be_before_end_date'.tr(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCategorySection(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('category_label'.tr(), style: theme.textTheme.titleMedium),
        SizedBox(height: Sizes.height_8),
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          hint: Text('choose_category'.tr(), style: theme.textTheme.bodyMedium),
          isExpanded: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: widget.categories
              .map((category) => DropdownMenuItem(
                    value: category,
                    child: Text(category, style: theme.textTheme.bodyMedium),
                  ))
              .toList(),
          onChanged: (value) => setState(() => _selectedCategory = value),
        ),
      ],
    );
  }

  Widget _buildPaymentStatusSection(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('payment_status_label'.tr(), style: theme.textTheme.titleMedium),
        SizedBox(height: Sizes.height_8),
        DropdownButtonFormField<bool>(
          value: _isPaid,
          hint: Text('choose_status'.tr(), style: theme.textTheme.bodyMedium),
          isExpanded: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: [
            DropdownMenuItem(
              value: true,
              child:
                  Text('paid_status'.tr(), style: theme.textTheme.bodyMedium),
            ),
            DropdownMenuItem(
              value: false,
              child:
                  Text('unpaid_status'.tr(), style: theme.textTheme.bodyMedium),
            ),
          ],
          onChanged: (value) => setState(() => _isPaid = value),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, ThemeData theme) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _hasDateError ? null : _applyFilters,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.vertical_16),
            ),
            child: Text(
              'apply_filters'.tr(),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ),
        ),
        SizedBox(height: Sizes.height_10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _resetFilters,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.vertical_16),
            ),
            child: Text(
              'reset_filters'.tr(),
              style: theme.textTheme.titleMedium,
            ),
          ),
        ),
      ],
    );
  }
}
