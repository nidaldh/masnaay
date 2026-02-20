import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:mahaly/widgets/sales/purchase_products_table.dart';
import 'package:provider/provider.dart';

class PurchaseFormDesktopLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final PurchaseProvider provider;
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
    required this.notesController,
    required this.searchController,
    required this.selectedDate,
    required this.onDateChanged,
    required this.isEditing,
    required this.onSubmit, // Make onSubmit a required parameter
  });

  @override
  Widget build(BuildContext context) {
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
                  SizedBox(height: Sizes.height_16),
                  _buildTotalsCard(context),
                ],
              ),
            ),

            SizedBox(width: Sizes.width_16),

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
    return Card(
      elevation: Sizes.elevation_2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                context, 'invoice_info'.tr(), Icons.receipt_long_outlined),
            SizedBox(height: Sizes.height_16),
            if (!isEditing)
              SwitchListTile(
                title: Text(
                  'include_products'.tr(),
                ),
                subtitle: Text(
                  provider.hasProducts
                      ? 'calculate_from_products'.tr()
                      : 'enter_total_manually'.tr(),
                ),
                value: provider.hasProducts,
                onChanged: provider.toggleHasProducts,
                activeColor: Theme.of(context).colorScheme.primary,
                inactiveTrackColor:
                    Theme.of(context).colorScheme.surfaceVariant,
              ),
            SizedBox(height: Sizes.height_16),
            _buildDateField(context),
            SizedBox(height: Sizes.height_16),
            CustomizedInputField(
              controller: notesController,
              labelText: 'notes'.tr(),
              icon: Icons.note,
              maxLines: 3,
              validator: (value) {
                if (provider.hasProducts) {
                  return null;
                }
                return value?.isEmpty ?? true ? 'notes_required'.tr() : null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalsCard(BuildContext context) {
    return Card(
      elevation: Sizes.elevation_2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                context, 'invoice_summary'.tr(), Icons.summarize),
            SizedBox(height: Sizes.height_16),
            if (!provider.hasProducts) ...[
              CustomizedInputField(
                controller: provider.totalController,
                labelText: 'total'.tr(),
                icon: Icons.attach_money,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'total_required'.tr();
                  }
                  if (num.tryParse(value) == null || num.parse(value) <= 0) {
                    return 'enter_valid_amount'.tr();
                  }
                  return null;
                },
              ),
            ],
            if (provider.hasProducts)
              if (provider.selectedProducts.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Text(
                      'no_products_added'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.5),
                          ),
                    ),
                  ),
                ),
            _buildDiscountSection(context),
            _purchaseTotalSummary(context),
            _buildSubmitButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsCard(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: Sizes.elevation_2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                context, 'products'.tr(), Icons.shopping_cart_outlined),
            SizedBox(height: Sizes.height_16),

            if (provider.hasProducts && !isEditing) ...[
              // Product search field
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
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
                  ),
                ),
              ),
              SizedBox(height: Sizes.height_8),
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: Sizes.iconSize_14,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  SizedBox(width: Sizes.width_4),
                  Expanded(
                    child: Text(
                      'select_product_hint'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_16),
            ],

            // Products table
            Expanded(
              child: provider.hasProducts
                  ? provider.selectedProducts.isEmpty
                      ? _buildEmptyProductsView(context)
                      : PurchaseProductsTable<PurchaseProductModel>()
                  : _buildManualModeView(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountSection(BuildContext context) {
    return CustomizedInputField(
      labelText: 'discount_value'.tr(),
      icon: Icons.money,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      value: provider.discount.toString(),
      onChanged: (value) {
        provider.setDiscount(num.tryParse(value) ?? 0);
      },
    );
  }

  Widget _purchaseTotalSummary(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSummaryItem(
            context, 'invoice_total'.tr(), '${provider.getTotal()} ₪'),
        SizedBox(height: Sizes.height_8),
        if (provider.discount > 0) ...[
          _buildSummaryItem(
            context,
            'discount'.tr(),
            '${provider.discount} ₪',
            isDiscount: true,
          ),
          _buildSummaryItem(
            context,
            'total_after_discount'.tr(),
            '${provider.getFinalTotal()} ₪',
            isTotal: true,
          ),
        ],
        SizedBox(height: Sizes.height_16),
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
          size: Sizes.iconSize_20,
          color: theme.colorScheme.primary,
        ),
        SizedBox(width: Sizes.width_8),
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
              size: Sizes.iconSize_20,
              color: theme.colorScheme.primary,
            ),
            SizedBox(width: Sizes.width_8),
            Text(
              'invoice_date'.tr(),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: Sizes.height_8),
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
            fontWeight: isTotal ? FontWeight.bold : null,
            color: isDiscount ? Colors.green : null,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : null,
            color: isTotal ? theme.colorScheme.primary : null,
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
            size: Sizes.iconSize_50,
            color: theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'no_products'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'add_products_hint'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildManualModeView(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: Sizes.iconSize_50,
            color: theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'manual_entry_mode'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'enable_products_hint'.tr(),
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
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: Sizes.height_50,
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
            borderRadius: BorderRadius.circular(Sizes.radius_15),
          ),
          backgroundColor: colorScheme.primaryContainer,
        ),
        icon: Icon(
          Icons.check_circle_outline,
          color: colorScheme.onPrimaryContainer,
        ),
        label: provider.isLoading
            ? SizedBox(
                height: Sizes.height_25,
                width: Sizes.width_20,
                child: CircularProgressIndicator(
                  strokeWidth: Sizes.size_2,
                  color: colorScheme.onPrimaryContainer,
                ),
              )
            : Text(
                isEditing ? 'update_invoice'.tr() : 'save_invoice'.tr(),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
              ),
      ),
    );
  }
}
