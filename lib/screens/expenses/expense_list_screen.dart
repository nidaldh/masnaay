import 'package:flutter/material.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:provider/provider.dart';

import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/expenses/desktop_expense_list_layout.dart';
import 'package:mahaly/screens/expenses/mobile_expense_list_layout.dart';
import 'package:mahaly/screens/responsive_layout.dart';
import 'package:mahaly/utils/sizes.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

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
        Builder(
          builder: (context) {
            if (MediaQuery.of(context).size.width < 900) {
              return IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: () {
                  _showFilterBottomSheet(
                      context, context.read<ExpenseProvider>());
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, child) {
          return ResponsiveLayout(
            mobileBody: MobileExpenseListLayout(
              expenseProvider: expenseProvider,
              showFilterBottomSheet: _showFilterBottomSheet,
            ),
            desktopBody: DesktopExpenseListLayout(
              expenseProvider: expenseProvider,
            ),
          );
        },
      ),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () {
            navigateTo('/expense/add');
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
                        firstDate: DateTime(2024),
                        lastDate: DateTime.now(),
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
}
