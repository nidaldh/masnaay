import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/responsive/responsive_layout.dart';
import 'package:mahaly/screens/expenses/layouts/expense_form_mobile.dart';
import 'package:mahaly/screens/expenses/layouts/expense_form_desktop.dart';
import 'package:mahaly/utils/sizes.dart';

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

  bool _isFormValid() {
    return _formKey.currentState?.validate() ?? false;
  }

  Future<void> _addNewCategory(expenseProvider) async {
    final theme = Theme.of(context);
    final TextEditingController categoryController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'addNewCategory'.tr(),
            style: theme.textTheme.titleLarge,
          ),
          content: TextField(
            controller: categoryController,
            decoration: InputDecoration(
              labelText: 'categoryName'.tr(),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
            ),
            style: theme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'cancelButton'.tr(),
                style: theme.textTheme.titleMedium,
              ),
            ),
            ElevatedButton(
              onPressed: () {
                expenseProvider.categories.add(categoryController.text.trim());
                setState(() {
                  selectedCategory = categoryController.text.trim();
                });
                Navigator.of(context).pop();
              },
              child: Text(
                'add'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context, listen: true);
    final isEditing = widget.expense != null;

    void onSubmit() async {
      if (_isFormValid()) {
        errorMessages.clear();
        try {
          if (isEditing) {
            await expenseProvider.editExpense(
              context,
              widget.expense!.id,
              nameController.text,
              selectedCategory!,
              dateFormatter.format(selectedDate),
              num.parse(totalController.text),
              num.parse(totalController.text), // Paid amount = total in edit
            );
            if (mounted) {
              successSnackBar(context, 'expenseUpdatedSuccessfully'.tr());
              context.pop();
            }
          } else {
            await expenseProvider.addExpense(
              context,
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
            );
            if (errorMessages.isEmpty && mounted) {
              successSnackBar(context, 'expenseAddedSuccessfully'.tr());
              context.pop();
            }
          }
        } catch (e) {
          // Error handling is already done in provider
        }
      }
      if (mounted) {
        setState(() {});
      }
    }

    void onCategoryChanged(String? value) {
      setState(() {
        selectedCategory = value;
      });
    }

    void onFullyPaidChanged(bool value) {
      setState(() {
        isFullyPaid = value;
        if (isFullyPaid && totalController.text.isNotEmpty) {
          paidAmountController.text = totalController.text;
        } else if (!isFullyPaid) {
          paidAmountController.clear();
        }
      });
    }

    void onDateChanged(DateTime? date) {
      if (date != null) {
        setState(() {
          selectedDate = date;
        });
      }
    }

    return BaseScreen(
      title: isEditing ? 'editExpense'.tr() : 'addExpense'.tr(),
      body: ResponsiveLayout(
        mobileBody: ExpenseFormMobileLayout(
          nameController: nameController,
          totalController: totalController,
          paidAmountController: paidAmountController,
          formKey: _formKey,
          isFullyPaid: isFullyPaid,
          onFullyPaidChanged: onFullyPaidChanged,
          selectedDate: selectedDate,
          onDateChanged: onDateChanged,
          selectedCategory: selectedCategory,
          categories: expenseProvider.categories,
          onCategoryChanged: onCategoryChanged,
          onAddCategory: () => _addNewCategory(expenseProvider),
          errorMessages: errorMessages,
          onSubmit: onSubmit,
          isEditing: isEditing,
        ),
        desktopBody: ExpenseFormDesktopLayout(
          nameController: nameController,
          totalController: totalController,
          paidAmountController: paidAmountController,
          formKey: _formKey,
          isFullyPaid: isFullyPaid,
          onFullyPaidChanged: onFullyPaidChanged,
          selectedDate: selectedDate,
          onDateChanged: onDateChanged,
          selectedCategory: selectedCategory,
          categories: expenseProvider.categories,
          onCategoryChanged: onCategoryChanged,
          onAddCategory: () => _addNewCategory(expenseProvider),
          errorMessages: errorMessages,
          onSubmit: onSubmit,
          isEditing: isEditing,
        ),
      ),
    );
  }
}
