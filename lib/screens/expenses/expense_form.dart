import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/controllers/expense_controller.dart';
import 'package:mahaly/models/expense_model.dart';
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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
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

  Future<void> _addNewCategory() async {
    final TextEditingController categoryController = TextEditingController();
    final ExpenseController expenseController = Get.find();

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
                expenseController.categories
                    .add(categoryController.text.trim());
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
    final ExpenseController expenseController = Get.find();
    final theme = Theme.of(context);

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
                        items: expenseController.categories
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
                      onPressed: _addNewCategory,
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
                        text: DateFormat('yyyy-MM-dd').format(selectedDate),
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
                  isNumber: true,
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
                    isNumber: true,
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
                        await expenseController
                            .addExpense(
                          nameController.text,
                          selectedCategory!,
                          DateFormat('yyyy-MM-dd').format(selectedDate),
                          num.parse(totalController.text),
                          num.tryParse(
                                isFullyPaid
                                    ? totalController.text
                                    : paidAmountController.text,
                              ) ??
                              0,
                        )
                            .catchError((e) {
                          if (e is Map<String, String>) {
                            errorMessages = e;
                          }
                        });
                        if (errorMessages.isEmpty) {
                          Get.back();
                          Get.snackbar(
                            'نجاح',
                            'تمت العملية بنجاح!',
                            snackPosition: SnackPosition.bottom,
                            backgroundColor: Colors.green,
                            colorText: Colors.white,
                            duration: const Duration(seconds: 2),
                          );
                        }
                      }
                      setState(() {});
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
