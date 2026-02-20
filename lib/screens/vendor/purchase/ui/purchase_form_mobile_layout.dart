import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:mahaly/widgets/sales/purchase_products_table.dart';
import 'package:provider/provider.dart';

class PurchaseFormMobileLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final PurchaseProvider provider;
  final TextEditingController totalController;
  final TextEditingController notesController;
  final TextEditingController searchController;
  final DateTime selectedDate;
  final Function(DateTime) onDateChanged;
  final bool isEditing; // To know if it's an edit or create operation
  final VoidCallback onSubmit; // Add onSubmit callback

  const PurchaseFormMobileLayout({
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
            if (provider.hasProducts && !isEditing) ...[
              _buildSectionHeader(context, 'البحث عن منتج', Icons.search),
              const SizedBox(height: 8),
              Consumer<ProductProvider>(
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
              const SizedBox(height: 16),
            ],
            _buildDateSelector(context),
            const SizedBox(height: 16),
            _buildSectionHeader(context, 'تفاصيل الفاتورة', Icons.description),
            const SizedBox(height: 8),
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
            const SizedBox(height: 16),
            if (provider.hasProducts) ...[
              _buildSectionHeader(
                  context, 'المنتجات المضافة', Icons.shopping_cart),
              const SizedBox(height: 8),
              PurchaseProductsTable<PurchaseProductModel>(),
              const SizedBox(height: 16),
              _buildDiscountSection(context),
            ] else
              _buildTotalSection(context),
            const SizedBox(height: 24),
            _buildSubmitButton(context),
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
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null && picked != selectedDate) {
                  onDateChanged(picked);
                }
              }
            : null,
      ),
    );
  }

  Widget _buildTotalSection(BuildContext context) {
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
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              value: provider.discount.toString(),
              onChanged: (value) {
                provider.setDiscount(num.tryParse(value) ?? 0);
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'المجموع قبل الخصم:',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  '${provider.getTotal()} ₪',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            if (provider.discount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الخصم:',
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      '${provider.discount} ₪',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'المجموع النهائي:',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${provider.getFinalTotal()} ₪',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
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
                  formKey.currentState?.save();
                  onSubmit();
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
