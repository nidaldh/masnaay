import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:mahaly/widgets/sales/purchase_products_table.dart';
import 'package:provider/provider.dart';

class PurchaseFormDesktopLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final PurchaseProvider provider;
  final TextEditingController totalController;
  final TextEditingController notesController;
  final TextEditingController searchController;
  final DateTime selectedDate;
  final Function(DateTime) onDateChanged;
  final bool isEditing; // To know if it's an edit or create operation
  final VoidCallback onSubmit; // Add onSubmit callback

  const PurchaseFormDesktopLayout({
    super.key,
    required this.formKey,
    required this.provider,
    required this.totalController,
    required this.notesController,
    required this.searchController,
    required this.selectedDate,
    required this.onDateChanged,
    required this.isEditing,
    required this.onSubmit, // Make onSubmit a required parameter
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: ResponsiveUtils.getPaddingForScreenType(context),
      child: Form(
        key: formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left panel - form controls
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildInputsCard(context),
                  SizedBox(height: 16),
                  _buildTotalsCard(context),
                ],
              ),
            ),

            SizedBox(width: 16),

            // Right panel - products table
            Expanded(
              flex: 8,
              child: _buildProductsCard(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputsCard(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                context, 'معلومات الفاتورة', Icons.receipt_long_outlined),
            const SizedBox(height: 16),
            if (!isEditing)
              SwitchListTile(
                title: Text(
                  'تضمين المنتجات',
                  style: theme.textTheme.titleSmall,
                ),
                subtitle: Text(
                  provider.hasProducts
                      ? 'حساب المجموع من المنتجات'
                      : 'إدخال المجموع يدوياً',
                  style: theme.textTheme.bodySmall,
                ),
                value: provider.hasProducts,
                onChanged: provider.toggleHasProducts,
                activeColor: theme.colorScheme.primary,
                inactiveTrackColor: theme.colorScheme.surfaceVariant,
              ),
            const SizedBox(height: 16),
            _buildDateField(context),
            const SizedBox(height: 16),
            CustomizedInputField(
              controller: notesController,
              labelText: 'ملاحظات',
              icon: Icons.note,
              maxLines: 3,
              validator: (value) {
                if (provider.hasProducts) {
                  return null;
                }
                return value?.isEmpty ?? true ? 'يرجى إدخال ملاحظات' : null;
              },
            ),
            if (!provider.hasProducts) ...[
              const SizedBox(height: 16),
              CustomizedInputField(
                controller: totalController,
                labelText: 'المجموع',
                icon: Icons.attach_money,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال المجموع';
                  }
                  if (num.tryParse(value) == null || num.parse(value) <= 0) {
                    return 'يرجى إدخال قيمة صحيحة';
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTotalsCard(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context, 'ملخص الفاتورة', Icons.summarize),
            const SizedBox(height: 16),
            if (provider.hasProducts)
              if (provider.selectedProducts.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Text(
                      'لم يتم إضافة منتجات بعد',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ),
                )
              else
                _buildDiscountSection(context)
            else
              _buildManualTotalSection(context),
            if (provider.hasProducts &&
                provider.selectedProducts.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildSubmitButton(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductsCard(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                context, 'المنتجات', Icons.shopping_cart_outlined),
            const SizedBox(height: 16),

            if (provider.hasProducts && !isEditing) ...[
              // Product search field
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.3),
                  ),
                ),
                child: Consumer<ProductProvider>(
                  builder: (context, productProvider, _) =>
                      ProductAutocompleteField<ProductModel>(
                    searchController: searchController,
                    onSelected: (product) => provider.addProduct(
                      PurchaseProductModel(
                        productName: product.name,
                        price: product.salePrice,
                        quantity: 1,
                        productId: product.id,
                      ),
                    ),
                    displayStringForOption: (product) => product.name,
                    filterOption: (product, text) =>
                        product.name.toLowerCase().contains(text.toLowerCase()),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 14,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'اختر منتجًا من القائمة لإضافته',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Products table
            Expanded(
              child: provider.hasProducts
                  ? provider.selectedProducts.isEmpty
                      ? _buildEmptyProductsView(context)
                      : PurchaseProductsTable<PurchaseProductModel>()
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 48,
                            color: theme.colorScheme.onSurface.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'وضع الإدخال اليدوي',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'قم بتفعيل خيار "تضمين المنتجات" لإضافة منتجات للفاتورة',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.4),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.calendar_today),
        title: Text(dateFormatter.format(selectedDate)),
        onTap: !isEditing
            ? () async {
                final DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (pickedDate != null && pickedDate != selectedDate) {
                  onDateChanged(pickedDate);
                }
              }
            : null,
      ),
    );
  }

  Widget _buildTotalSection(PurchaseProvider provider) {
    if (!provider.hasProducts) {
      return CustomizedInputField(
        controller: totalController,
        labelText: 'المجموع',
        icon: Icons.attach_money,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'يرجى إدخال المجموع';
          }
          if (num.tryParse(value) == null || num.parse(value) <= 0) {
            return 'يرجى إدخال قيمة صحيحة';
          }
          return null;
        },
      );
    }

    return provider.selectedProducts.isEmpty
        ? const SizedBox.shrink()
        : Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'المجموع:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${provider.getTotal()} ₪',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  Widget _buildDiscountSection(BuildContext context) {
    final theme = Theme.of(context);

    if (!provider.hasProducts || provider.selectedProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.discount_outlined,
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'الخصم',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        CustomizedInputField(
          labelText: 'قيمة الخصم',
          icon: Icons.money,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          value: provider.discount.toString(),
          onChanged: (value) {
            provider.setDiscount(num.tryParse(value) ?? 0);
          },
        ),
        const SizedBox(height: 16),
        _buildSummaryItem(
            context, 'المجموع قبل الخصم:', '${provider.getTotal()} ₪'),
        if (provider.discount > 0)
          _buildSummaryItem(
            context,
            'الخصم:',
            '${provider.discount} ₪',
            isDiscount: true,
          ),
        const Divider(height: 24),
        _buildSummaryItem(
          context,
          'المجموع النهائي:',
          '${provider.getFinalTotal()} ₪',
          isTotal: true,
        ),
      ],
    );
  }

  Widget _buildManualTotalSection(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.money,
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'إجمالي الفاتورة',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'المجموع المدخل:',
              style: theme.textTheme.bodyMedium,
            ),
            Text(
              '${totalController.text} ₪',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildSubmitButton(context),
      ],
    );
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'تاريخ الفاتورة',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DateDropdowns(
          selectedDay: selectedDate.day,
          selectedMonth: selectedDate.month,
          selectedYear: selectedDate.year,
          onDayChanged: (day) {
            if (day != null && !isEditing) {
              onDateChanged(DateTime(
                selectedDate.year,
                selectedDate.month,
                day,
              ));
            }
          },
          onMonthChanged: (month) {
            if (month != null && !isEditing) {
              // Adjust day if necessary for the new month
              final daysInNewMonth =
                  DateDropdowns.daysInMonth(selectedDate.year, month);
              final newDay = selectedDate.day > daysInNewMonth
                  ? daysInNewMonth
                  : selectedDate.day;

              onDateChanged(DateTime(
                selectedDate.year,
                month,
                newDay,
              ));
            }
          },
          onYearChanged: (year) {
            if (year != null && !isEditing) {
              onDateChanged(DateTime(
                year,
                selectedDate.month,
                selectedDate.day,
              ));
            }
          },
          title: null, // We're using our own title row above
        ),
      ],
    );
  }

  Widget _buildSummaryItem(BuildContext context, String label, String value,
      {bool isDiscount = false, bool isTotal = false}) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isDiscount
                ? theme.colorScheme.error
                : theme.colorScheme.onSurface,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyProductsView(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 48,
            color: theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد منتجات مضافة',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'استخدم حقل البحث لإضافة منتجات إلى الفاتورة',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: provider.isLoading
            ? null
            : () {
                if (formKey.currentState?.validate() ?? false) {
                  // Validation and submission logic will be handled by the parent widget
                  formKey.currentState?.save();
                  onSubmit(); // Call the onSubmit callback
                }
              },
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: colorScheme.primaryContainer,
        ),
        icon: Icon(
          Icons.check_circle_outline,
          color: colorScheme.onPrimaryContainer,
        ),
        label: provider.isLoading
            ? SizedBox(
                height: 25,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.onPrimaryContainer,
                ),
              )
            : Text(
                isEditing ? 'تحديث الفاتورة' : 'حفظ الفاتورة',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
      ),
    );
  }
}
