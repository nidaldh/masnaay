import 'package:flutter/material.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:provider/provider.dart';

import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({Key? key}) : super(key: key);

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        final expenseProvider = context.read<ExpenseProvider>();
        expenseProvider.fetchExpenses();
        expenseProvider.fetchCategories();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'المصاريف',
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: () {
            _showFilterBottomSheet(context, context.read<ExpenseProvider>());
          },
        ),
      ],
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, child) {
          if (expenseProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (expenseProvider.expenses.isEmpty) {
            return _buildEmptyState(context);
          } else {
            return Column(
              children: [
                _ExpenseSummaryCard(expenseProvider: expenseProvider),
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
                        return _ExpenseListTile(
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
        },
      ),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () {
            router.push('/expense/add');
          },
          child: const Icon(Icons.add),
        ),
      ],
    );
  }

  void _showFilterBottomSheet(
    BuildContext context,
    ExpenseProvider expenseProvider,
  ) {
    DateTimeRange? selectedDateRange;
    String? selectedCategory;
    bool? isPaid;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Sizes.radius_16)),
      ),
      // For larger filter content, wrap in SingleChildScrollView
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: Sizes.paddingAll_16,
                right: Sizes.paddingAll_16,
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: Sizes.paddingAll_16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تصفية حسب',
                    style: TextStyle(
                      fontSize: Sizes.textSize_18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: Sizes.height_16),

                  // Date Range
                  ListTile(
                    title: const Text('التاريخ'),
                    trailing: Text(
                      selectedDateRange == null
                          ? 'اختر تاريخ'
                          : '${dateFormatter.format(selectedDateRange!.start)}'
                              ' - '
                              '${dateFormatter.format(selectedDateRange!.end)}',
                    ),
                    onTap: () async {
                      final DateTimeRange? picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2021),
                        lastDate: DateTime(2101),
                      );
                      if (picked != null) {
                        setState(() {
                          selectedDateRange = picked;
                        });
                      }
                    },
                  ),
                  const Divider(),

                  // Category
                  ListTile(
                    title: const Text('الفئة'),
                    trailing: DropdownButton<String>(
                      value: selectedCategory,
                      hint: const Text('اختر فئة'),
                      items: expenseProvider.categories.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedCategory = newValue;
                        });
                      },
                    ),
                  ),
                  const Divider(),

                  // Paid or Unpaid
                  ListTile(
                    title: const Text('حالة الدفع'),
                    trailing: DropdownButton<bool>(
                      value: isPaid,
                      hint: const Text('اختر الحالة'),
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
                          isPaid = newValue;
                        });
                      },
                    ),
                  ),
                  SizedBox(height: Sizes.height_16),

                  // APPLY FILTER
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        expenseProvider.fetchExpenses(
                          dateRange: selectedDateRange,
                          category: selectedCategory,
                          isPaid: isPaid,
                        );
                        Navigator.pop(context);
                      },
                      child: const Text('تطبيق الفلاتر'),
                    ),
                  ),
                  SizedBox(height: Sizes.height_16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- EMPTY STATE ---
  Widget _buildEmptyState(BuildContext context) {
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

class _ExpenseSummaryCard extends StatelessWidget {
  final ExpenseProvider expenseProvider;

  const _ExpenseSummaryCard({super.key, required this.expenseProvider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      // elevation: Sizes.elevation_4,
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
                  '₪${expenseProvider.totalAmount.toStringAsFixed(1)}',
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
                  '₪${expenseProvider.unpaidAmount.toStringAsFixed(1)}',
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
class _ExpenseListTile extends StatelessWidget {
  final dynamic expense; // Replace 'dynamic' with your actual Expense model
  final VoidCallback onTap;

  const _ExpenseListTile({
    Key? key,
    required this.expense,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isUnpaid = (expense.unpaidAmount ?? 0) > 0;

    return Card(
      // margin: EdgeInsets.symmetric(vertical: Sizes.vertical_10),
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
            if (isUnpaid) _UnpaidChip(),
          ],
        ),

        // Subtitle: Category, Date, and Amounts
        subtitle: Padding(
          padding: EdgeInsets.only(top: Sizes.paddingAll_8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SubtitleLine(
                label: 'الفئة',
                value: expense.category,
              ),
              _SubtitleLine(
                label: 'التاريخ',
                value: expense.date, // Or format the date using intl if needed
              ),
              _SubtitleLine(
                label: 'المجموع',
                value: '₪${expense.total.toStringAsFixed(1)}',
              ),
              if (isUnpaid)
                _SubtitleLine(
                  label: 'المبلغ غير المدفوع',
                  value: '₪${expense.unpaidAmount!.toStringAsFixed(1)}',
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

/// A small widget for a line of subtitle info: label + value.
class _SubtitleLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SubtitleLine({
    Key? key,
    required this.label,
    required this.value,
    this.valueColor,
  }) : super(key: key);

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

class _UnpaidChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Chip(
      label: const Text('غير مدفوع'),
      backgroundColor: Colors.red.withOpacity(0.1),
      labelStyle: TextStyle(color: Colors.red),
      avatar: const Icon(Icons.warning, size: 18, color: Colors.red),
    );
  }
}
