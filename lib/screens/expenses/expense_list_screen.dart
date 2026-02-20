import 'package:flutter/material.dart';
import 'package:mahaly/utils/date_range_validator.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/expenses/desktop_expense_list_layout.dart';
import 'package:mahaly/screens/expenses/mobile_expense_list_layout.dart';
import 'package:mahaly/screens/responsive_layout.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';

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
      title: 'expense_list_title'.tr(),
      actions: [
        Builder(
          builder: (context) {
            if (MediaQuery.of(context).size.width < 900) {
              return IconButton(
                icon: Icon(
                  Icons.filter_list,
                  size: Sizes.iconSize_24,
                ),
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
          child: Icon(
            Icons.add,
            size: Sizes.iconSize_24,
          ),
        ),
      ],
    );
  }

  void _showFilterBottomSheet(
    BuildContext context,
    ExpenseProvider expenseProvider,
  ) {
    // Initialize filter state with current values from provider
    // This ensures the filter UI reflects the current active filters
    DateTimeRange? currentDateRange = expenseProvider.currentDateRange;
    DateTime? startDate = currentDateRange?.start;
    DateTime? endDate = currentDateRange?.end;

    // Validate the date range when initializing
    String? dateValidationError =
        DateRangeValidator.validateDateRange(startDate, endDate);

    String? selectedCategory = expenseProvider.currentCategory;
    bool? isPaid = expenseProvider.currentIsPaid;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Sizes.radius_16)),
      ),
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
                    'filter_by'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  SizedBox(height: Sizes.height_16),

                  // Date Range Section
                  Text(
                    'date_range_label'.tr(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: Sizes.height_8),

                  // Start Date Dropdowns
                  DateDropdowns(
                    title: 'start_date_label'.tr(),
                    selectedDate: startDate,
                    onDateChanged: (date) {
                      setState(() {
                        startDate = date;
                        // Validate date range whenever either date changes
                        dateValidationError =
                            DateRangeValidator.validateDateRange(
                                startDate, endDate);
                      });
                    },
                    yearsInPast: 5,
                    yearsInFuture: 0,
                  ),
                  SizedBox(height: Sizes.height_12),

                  // End Date Dropdowns
                  DateDropdowns(
                    title: 'end_date_label'.tr(),
                    selectedDate: endDate,
                    onDateChanged: (date) {
                      setState(() {
                        endDate = date;
                        // Validate date range whenever either date changes
                        dateValidationError =
                            DateRangeValidator.validateDateRange(
                                startDate, endDate);
                      });
                    },
                    yearsInPast: 5,
                    yearsInFuture: 0,
                  ),

                  // Show validation error if any
                  if (dateValidationError != null) ...[
                    SizedBox(height: Sizes.height_8),
                    Text(
                      dateValidationError!,
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],

                  const Divider(),

                  // Category
                  ListTile(
                    title: Text(
                      'category_label'.tr(),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    trailing: DropdownButton<String>(
                      value: selectedCategory,
                      hint: Text(
                        'choose_category'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      items: expenseProvider.categories.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(
                            category,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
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
                    title: Text(
                      'payment_status_label'.tr(),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    trailing: DropdownButton<bool>(
                      value: isPaid,
                      hint: Text(
                        'choose_status'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      items: [
                        DropdownMenuItem<bool>(
                          value: true,
                          child: Text(
                            'paid_status'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        DropdownMenuItem<bool>(
                          value: false,
                          child: Text(
                            'unpaid_status'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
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

                  // APPLY AND RESET FILTER BUTTONS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // RESET BUTTON
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            startDate = null;
                            endDate = null;
                            dateValidationError = null;
                            selectedCategory = null;
                            isPaid = null;
                          });

                          // Reset filters in provider
                          expenseProvider.fetchExpenses(
                            dateRange: null,
                            category: null,
                            isPaid: null,
                          );
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: Sizes.paddingAll_16,
                            vertical: Sizes.vertical_12,
                          ),
                        ),
                        child: Text(
                          'reset_filters'.tr(),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      SizedBox(width: Sizes.width_16),

                      // APPLY FILTER BUTTON
                      ElevatedButton(
                        onPressed: dateValidationError != null
                            ? null
                            : () {
                                // Create DateTimeRange from individual dates
                                final dateRange =
                                    DateRangeValidator.createDateRange(
                                        startDate, endDate);

                                // Apply filters
                                expenseProvider.fetchExpenses(
                                  dateRange: dateRange,
                                  category: selectedCategory,
                                  isPaid: isPaid,
                                );
                                Navigator.pop(context);
                              },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: Sizes.paddingAll_24,
                            vertical: Sizes.vertical_12,
                          ),
                        ),
                        child: Text(
                          'apply_filters'.tr(),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: dateValidationError != null
                                    ? Theme.of(context).disabledColor
                                    : Theme.of(context).colorScheme.onPrimary,
                              ),
                        ),
                      ),
                    ],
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
