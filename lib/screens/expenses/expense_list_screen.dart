import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/controllers/expense_controller.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/expenses/expense_detail_screen.dart';
import 'package:mahaly/screens/expenses/expense_form.dart';

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'المصاريف',
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: () {
            _showFilterBottomSheet(context);
          },
        ),
      ],
      body: GetBuilder<ExpenseController>(
        init: ExpenseController(),
        builder: (controller) {
          if (controller.expenses.isEmpty) {
            return _buildEmptyState(context);
          } else {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 10.0),
                  child: Card(
                    elevation: 4.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'المجموع : ₪${controller.totalAmount.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            ' غير المدفوع: ₪${controller.unpaidAmount.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: controller.expenses.length,
                    itemBuilder: (context, index) {
                      final expense = controller.expenses[index];
                      final unpaidAmount = expense.total - expense.paidAmount;
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        elevation: 3.0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 12.0),
                          title: Text(
                            expense.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),
                              Text('الفئة: ${expense.category}',
                                  style: const TextStyle(fontSize: 14)),
                              Text('التاريخ: ${expense.date}',
                                  style: const TextStyle(fontSize: 14)),
                              Text(
                                  'المجموع: ₪${expense.total.toStringAsFixed(2)}',
                                  style: const TextStyle(fontSize: 14)),
                              if (unpaidAmount > 0)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Text(
                                    'المبلغ غير المدفوع: ₪${unpaidAmount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        color: Colors.red, fontSize: 14),
                                  ),
                                ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.info_outline,
                                color: Colors.blue),
                            onPressed: () {
                              Get.to(() =>
                                  ExpenseDetailScreen(expenseId: expense.id));
                            },
                          ),
                          onTap: () {
                            Get.to(() =>
                                ExpenseDetailScreen(expenseId: expense.id));
                          },
                        ),
                      );
                    },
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
            Get.to(() => const ExpenseFormScreen());
          },
          child: const Icon(Icons.add),
        ),
      ],
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final ExpenseController controller = Get.find();
    DateTimeRange? selectedDateRange;
    String? selectedCategory;
    bool? isPaid;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تصفية حسب',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('تاريخ'),
                    trailing: Text(selectedDateRange == null
                        ? 'اختر تاريخ'
                        : '${DateFormat('yyyy-MM-dd').format(selectedDateRange!.start)} - ${DateFormat('yyyy-MM-dd').format(selectedDateRange!.end)}'),
                    onTap: () async {
                      final DateTimeRange? picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2000),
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
                  ListTile(
                    title: const Text('الفئة'),
                    trailing: DropdownButton<String>(
                      value: selectedCategory,
                      hint: const Text('اختر فئة'),
                      items: controller.categories.map((String category) {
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
                  ListTile(
                    title: const Text('مدفوع'),
                    trailing: DropdownButton<bool>(
                      value: isPaid,
                      hint: const Text('اختر حالة'),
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
                  const SizedBox(height: 16),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.fetchExpenses(
                          dateRange: selectedDateRange,
                          category: selectedCategory,
                          isPaid: isPaid,
                        );
                        Navigator.pop(context);
                      },
                      child: const Text('تطبيق الفلاتر'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 100,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 20),
            Text(
              'لا توجد مصاريف',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              'أضف مصاريف جديدة لبدء تتبع نفقاتك.',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Colors.grey.shade600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Get.to(() => const ExpenseFormScreen());
              },
              child: const Text('إضافة مصاريف'),
            ),
          ],
        ),
      ),
    );
  }
}
