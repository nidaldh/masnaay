import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';

class ExpenseFormDesktopLayout extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController totalController;
  final TextEditingController paidAmountController;
  final GlobalKey<FormState> formKey;
  final bool isFullyPaid;
  final Function(bool) onFullyPaidChanged;
  final DateTime selectedDate;
  final Function(DateTime?) onDateChanged;
  final String? selectedCategory;
  final List<String> categories;
  final Function(String?) onCategoryChanged;
  final Function() onAddCategory;
  final Map<String, String> errorMessages;
  final Function() onSubmit;
  final bool isEditing;

  const ExpenseFormDesktopLayout({
    super.key,
    required this.nameController,
    required this.totalController,
    required this.paidAmountController,
    required this.formKey,
    required this.isFullyPaid,
    required this.onFullyPaidChanged,
    required this.selectedDate,
    required this.onDateChanged,
    required this.selectedCategory,
    required this.categories,
    required this.onCategoryChanged,
    required this.onAddCategory,
    required this.errorMessages,
    required this.onSubmit,
    required this.isEditing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title with larger font for desktop
              Text(
                isEditing ? 'editExpense'.tr() : 'addExpense'.tr(),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.primaryColor,
                ),
              ),
              SizedBox(height: Sizes.height_24),

              // Two-column layout for form fields
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column - Basic Info (Name, Category, Date)
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Sizes.radius_12),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Section title
                            Text(
                              'basicInfo'.tr(),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: Sizes.height_20),

                            // Name Field
                            CustomizedInputField(
                              controller: nameController,
                              labelText: 'expenseName'.tr(),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'pleaseEnterExpenseName'.tr();
                                }
                                return null;
                              },
                            ),
                            if (errorMessages.containsKey('name'))
                              Padding(
                                padding: EdgeInsets.only(
                                    top: Sizes.paddingTop_4,
                                    left: Sizes.paddingAll_8),
                                child: Text(
                                  errorMessages['name']!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            SizedBox(height: Sizes.height_20),

                            // Category Dropdown and Add Category Button
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: selectedCategory,
                                    decoration: InputDecoration(
                                      labelText: 'expenseCategory'.tr(),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                            Sizes.radius_8),
                                      ),
                                    ),
                                    items: categories
                                        .map((category) => DropdownMenuItem(
                                              value: category,
                                              child: Text(category),
                                            ))
                                        .toList(),
                                    onChanged: onCategoryChanged,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'pleaseSelectCategory'.tr();
                                      }
                                      return null;
                                    },
                                    hint: Text('selectCategory'.tr()),
                                  ),
                                ),
                                SizedBox(width: Sizes.width_8),
                                IconButton(
                                  icon: Icon(Icons.add_circle,
                                      color: theme.primaryColor),
                                  onPressed: onAddCategory,
                                  tooltip: 'addNewCategory'.tr(),
                                ),
                              ],
                            ),
                            if (errorMessages.containsKey('category'))
                              Padding(
                                padding: EdgeInsets.only(
                                    top: Sizes.paddingTop_4,
                                    left: Sizes.paddingAll_8),
                                child: Text(
                                  errorMessages['category']!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            SizedBox(height: Sizes.height_20),

                            // Date Field
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'expenseDate'.tr(),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.primaryColorDark,
                                  ),
                                ),
                                SizedBox(height: Sizes.height_8),
                                DateDropdowns(
                                  selectedDate: selectedDate,
                                  onDateChanged: onDateChanged,
                                  yearsInPast: 5,
                                  yearsInFuture: 0,
                                ),
                              ],
                            ),
                            if (errorMessages.containsKey('date'))
                              Padding(
                                padding: EdgeInsets.only(
                                    top: Sizes.paddingTop_4,
                                    left: Sizes.paddingAll_8),
                                child: Text(
                                  errorMessages['date']!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: Sizes.width_24),

                  // Right column - Payment Info
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Sizes.radius_12),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Section title
                            Text(
                              'paymentInfo'.tr(),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: Sizes.height_20),

                            // Total Amount Field
                            CustomizedInputField(
                              controller: totalController,
                              labelText: 'expenseTotal'.tr(),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'pleaseEnterValidAmount'.tr();
                                }
                                if (num.tryParse(value) == null) {
                                  return 'pleaseEnterValidAmount'.tr();
                                }
                                return null;
                              },
                              onChanged: (value) {
                                if (isFullyPaid && value.isNotEmpty) {
                                  paidAmountController.text = value;
                                }
                              },
                            ),
                            if (errorMessages.containsKey('total'))
                              Padding(
                                padding: EdgeInsets.only(
                                    top: Sizes.paddingTop_4,
                                    left: Sizes.paddingAll_8),
                                child: Text(
                                  errorMessages['total']!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            SizedBox(height: Sizes.height_20),

                            // Fully Paid Checkbox - with more padding and better styling for desktop
                            if (!isEditing) ...[
                              Container(
                                padding: EdgeInsets.all(Sizes.paddingAll_12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: theme.dividerColor),
                                  borderRadius:
                                      BorderRadius.circular(Sizes.radius_8),
                                ),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: isFullyPaid,
                                      onChanged: (value) {
                                        onFullyPaidChanged(value ?? true);
                                        if (value == true &&
                                            totalController.text.isNotEmpty) {
                                          paidAmountController.text =
                                              totalController.text;
                                        } else if (value == false) {
                                          paidAmountController.clear();
                                        }
                                      },
                                    ),
                                    GestureDetector(
                                      onTap: () =>
                                          onFullyPaidChanged(!isFullyPaid),
                                      child: Text(
                                        'fullyPaid'.tr(),
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: Sizes.height_20),
                            ],

                            // Paid Amount Field - Only visible if not fully paid and not editing
                            if (!isEditing && !isFullyPaid)
                              Column(
                                children: [
                                  CustomizedInputField(
                                    controller: paidAmountController,
                                    labelText: 'expensePaidAmount'.tr(),
                                    keyboardType: TextInputType.number,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'pleaseEnterPaidAmount'.tr();
                                      }
                                      if (num.tryParse(value) == null) {
                                        return 'pleaseEnterValidAmount'.tr();
                                      }
                                      final total =
                                          num.tryParse(totalController.text) ??
                                              0;
                                      final paid = num.tryParse(value) ?? 0;
                                      if (paid > total) {
                                        return 'paidAmountCannotExceedTotal'
                                            .tr();
                                      }
                                      return null;
                                    },
                                  ),
                                  if (errorMessages.containsKey('paid_amount'))
                                    Padding(
                                      padding: EdgeInsets.only(
                                          top: Sizes.paddingTop_4,
                                          left: Sizes.paddingAll_8),
                                      child: Text(
                                        errorMessages['paid_amount']!,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.error,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: Sizes.height_30),

              // Submit Button - Centered with a maximum width for better UX
              Center(
                child: SizedBox(
                  width: 300,
                  height: Sizes.height_50,
                  child: ElevatedButton(
                    onPressed: onSubmit,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Sizes.radius_10),
                      ),
                    ),
                    child: Text(
                      isEditing ? 'updateExpense'.tr() : 'saveExpense'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
