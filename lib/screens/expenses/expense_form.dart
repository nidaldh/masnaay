import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class ExpenseFormScreen extends StatefulWidget {
  final ExpenseModel? expense;

  const ExpenseFormScreen({super.key, this.expense});

  @override
  _ExpenseFormScreenState createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController totalController = TextEditingController();
  final TextEditingController paidAmountController = TextEditingController();
  bool isFullyPaid = true;
  DateTime selectedDate = DateTime.now();
  final _formKey = GlobalKey<FormState>();
  String? selectedCategory;
  Map<String, String> errorMessages = {};

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      nameController.text = widget.expense!.name;
      selectedCategory = widget.expense!.category;
      totalController.text = widget.expense!.total.toString();
      paidAmountController.text = widget.expense!.paidAmount.toString();
      isFullyPaid = widget.expense!.total == widget.expense!.paidAmount;
      selectedDate = DateTime.parse(widget.expense!.date);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showAppDatePicker(
      context,
      initDate: selectedDate,
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  bool _isFormValid() {
    return _formKey.currentState?.validate() ?? false;
  }

  Future<void> _addNewCategory(expenseProvider) async {
    final TextEditingController categoryController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة فئة جديدة'),
          content: TextField(
            controller: categoryController,
            decoration: const InputDecoration(
              labelText: 'اسم الفئة',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                expenseProvider.categories.add(categoryController.text.trim());
                setState(() {
                  selectedCategory = categoryController.text.trim();
                });
                Navigator.of(context).pop();
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context, listen: true);
    return BaseScreen(
      title: 'إضافة مصروف',
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomizedInputField(
                  controller: nameController,
                  labelText: 'الاسم',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال الاسم';
                    }
                    return null;
                  },
                ),
                if (errorMessages.containsKey('name'))
                  Text(
                    errorMessages['name']!,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedCategory,
                        items: expenseProvider.categories
                            .map((category) => DropdownMenuItem(
                                  value: category,
                                  child: Text(category),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedCategory = value;
                          });
                        },
                        decoration: const InputDecoration(
                          labelText: 'الفئة',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى اختيار الفئة';
                          }
                          return null;
                        },
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add, color: theme.primaryColor),
                      onPressed: () => _addNewCategory(expenseProvider),
                    ),
                  ],
                ),
                if (errorMessages.containsKey('category'))
                  Text(
                    errorMessages['category']!,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: AbsorbPointer(
                    child: CustomizedInputField(
                      controller: TextEditingController(
                        text: dateFormatter.format(selectedDate),
                      ),
                      labelText: 'التاريخ',
                      icon:
                          Icon(Icons.calendar_today, color: theme.primaryColor)
                              .icon,
                    ),
                  ),
                ),
                if (errorMessages.containsKey('date'))
                  Text(
                    errorMessages['date']!,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 16),
                CustomizedInputField(
                  controller: totalController,
                  labelText: 'المجموع',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال المجموع';
                    }
                    if (num.tryParse(value) == null) {
                      return 'يرجى إدخال رقم صالح';
                    }
                    return null;
                  },
                ),
                if (errorMessages.containsKey('total'))
                  Text(
                    errorMessages['total']!,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: isFullyPaid,
                      onChanged: (value) {
                        setState(() {
                          isFullyPaid = value!;
                          if (isFullyPaid) {
                            paidAmountController.text = totalController.text;
                          } else {
                            paidAmountController.clear();
                          }
                        });
                      },
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          isFullyPaid = !isFullyPaid;
                        });
                      },
                      child: const Text(
                        'مدفوع بالكامل',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (!isFullyPaid)
                  CustomizedInputField(
                    controller: paidAmountController,
                    labelText: 'المبلغ المدفوع',
                    keyboardType: TextInputType.number,
                    errorText: errorMessages['paid_amount'],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال المبلغ المدفوع';
                      }
                      if (num.tryParse(value) == null) {
                        return 'يرجى إدخال رقم صالح';
                      }
                      if (num.parse(value) > num.parse(totalController.text)) {
                        return 'المبلغ المدفوع يجب أن يكون أقل من أو يساوي المجموع';
                      }
                      errorMessages.remove('paid_amount');
                      return null;
                    },
                  ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_isFormValid()) {
                        errorMessages.clear();
                        await expenseProvider
                            .addExpense(
                          context, // Added context
                          nameController.text,
                          selectedCategory!,
                          dateFormatter.format(selectedDate),
                          num.parse(totalController.text),
                          num.tryParse(
                                isFullyPaid
                                    ? totalController.text
                                    : paidAmountController.text,
                              ) ??
                              0,
                        )
                            .catchError((e, s) {
                          if (e is Map<String, String>) {
                            errorMessages = e;
                          }
                        });
                        if (errorMessages.isEmpty && mounted) {
                          // Added mounted check
                          successSnackBar(context, 'تمت العملية بنجاح');
                          context.pop();
                        }
                      }
                      if (mounted) {
                        // Added mounted check
                        setState(() {});
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    child: const Text('إضافة'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
