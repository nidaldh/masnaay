import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class DesktopPurchaseLayout extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final ContactModel? selectedVendor;
  final Function(ContactModel?) onVendorSelected;
  final TextEditingController productSearchController;
  final TextEditingController notesController;
  final DateTime selectedDate;
  final Function(DateTime?) onDateChanged;
  final VoidCallback onSubmit;
  final bool isSubmitting;

  const DesktopPurchaseLayout({
    super.key,
    required this.formKey,
    required this.selectedVendor,
    required this.onVendorSelected,
    required this.productSearchController,
    required this.notesController,
    required this.selectedDate,
    required this.onDateChanged,
    required this.onSubmit,
    required this.isSubmitting,
  });

  @override
  State<DesktopPurchaseLayout> createState() => _DesktopPurchaseLayoutState();
}

class _DesktopPurchaseLayoutState extends State<DesktopPurchaseLayout> {
  late final ContactProvider contactProvider;
  late final PurchaseProvider purchaseProvider;
  late final ProductProvider productProvider;

  @override
  void initState() {
    super.initState();
    contactProvider = Provider.of<ContactProvider>(context, listen: false);
    purchaseProvider = Provider.of<PurchaseProvider>(context, listen: false);
    productProvider = Provider.of<ProductProvider>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    final purchaseProvider = Provider.of<PurchaseProvider>(context);

    return Padding(
      padding: ResponsiveUtils.getPaddingForScreenType(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left panel - Purchase summary and vendor selection
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              child: Form(
                key: widget.formKey,
                child: Column(
                  spacing: Sizes.height_16,
                  children: [
                    // Vendor Selection Card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'purchase_select_vendor'.tr(),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),

                            ContactAutocomplete(
                              contactTypeToAdd: ContactType.vendor,
                              selectedContact: widget.selectedVendor,
                              onContactSelected: widget.onVendorSelected,
                              labelText: 'purchase_search_vendor'.tr(),
                              hintText: 'purchase_enter_vendor_name'.tr(),
                            ),

                            // Purchase type toggle
                            SwitchListTile(
                              title: Text(
                                'purchase_without_products'.tr(),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'purchase_without_products_hint'.tr(),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              value: !purchaseProvider.hasProducts,
                              onChanged: purchaseProvider.toggleHasProducts,
                              activeColor:
                                  Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'purchase_invoice_date'.tr(),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            DateDropdowns(
                              selectedDate: widget.selectedDate,
                              onDateChanged: widget.onDateChanged,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Totals Section
                    if (widget.selectedVendor != null &&
                        (purchaseProvider.selectedProducts.isNotEmpty ||
                            !purchaseProvider.hasProducts))
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'purchase_invoice_summary'.tr(),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              _buildTotalsSection(context, purchaseProvider),
                            ],
                          ),
                        ),
                      ),

                    if (widget.selectedVendor != null) ...[
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: Sizes.height_8,
                            children: [
                              Text(
                                'details'.tr(),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (!purchaseProvider.hasProducts)
                                CustomizedInputField(
                                  controller: purchaseProvider.totalController,
                                  labelText: 'purchase_final_total'.tr(),
                                  keyboardType: TextInputType.numberWithOptions(
                                      decimal: true),
                                  validator: (value) {
                                    if (value == null ||
                                        value.isEmpty ||
                                        double.tryParse(value) == null) {
                                      return 'purchase_invalid_value'.tr();
                                    }
                                    return null;
                                  },
                                  onChanged: (value) {
                                    setState(() {});
                                  },
                                ),
                              CustomizedInputField(
                                controller: purchaseProvider.discountController,
                                labelText: 'discount'.tr(),
                                keyboardType: TextInputType.numberWithOptions(
                                    decimal: true),
                                onChanged: (value) {
                                  purchaseProvider.notifyListeners();
                                },
                                validator: (value) {
                                  if (value != null &&
                                      value.isNotEmpty &&
                                      double.tryParse(value) == null) {
                                    return 'purchase_invalid_discount'.tr();
                                  }
                                  return null;
                                },
                              ),
                              CustomizedInputField(
                                controller: widget.notesController,
                                labelText: !purchaseProvider.hasProducts
                                    ? 'purchase_notes_required'.tr()
                                    : 'purchase_notes_optional'.tr(),
                                maxLines: 3,
                                validator: (value) {
                                  if (!purchaseProvider.hasProducts &&
                                      (value == null || value.isEmpty)) {
                                    return 'purchase_notes_required_error'.tr();
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: widget.isSubmitting
                              ? SizedBox(
                                  width: Sizes.iconSize_20,
                                  height: Sizes.iconSize_20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : Icon(Icons.save),
                          label: Text(widget.isSubmitting
                              ? 'purchase_saving'.tr()
                              : 'purchase_save_invoice'.tr()),
                          onPressed:
                              widget.isSubmitting ? null : widget.onSubmit,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                vertical: Sizes.paddingAll_16),
                            textStyle: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          SizedBox(width: Sizes.width_16),
          Expanded(
            flex: 8,
            child: widget.selectedVendor != null
                ? !purchaseProvider.hasProducts
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: Sizes.iconSize_64,
                              color: Colors.grey.shade400,
                            ),
                            Text(
                              'purchase_without_products_enabled'.tr(),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: Sizes.height_8),
                            Text(
                              'purchase_enter_total_and_notes'.tr(),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.grey.shade600),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : Card(
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'purchase_invoice_products'.tr(),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),

                              ProductAutocompleteField<ProductModel>(
                                searchController:
                                    widget.productSearchController,
                                onSelected: (product) {
                                  final purchaseProduct = PurchaseProductModel(
                                    productId: product.id,
                                    productName: product.name,
                                    price: (product.costPrice != null &&
                                            product.costPrice! > 0)
                                        ? product.costPrice!
                                        : product.salePrice,
                                    quantity: 1,
                                  );
                                  purchaseProvider.addProduct(purchaseProduct);
                                  widget.productSearchController.clear();
                                  FocusScope.of(context).unfocus();
                                },
                                displayStringForOption: (product) =>
                                    '${product.name} (${'purchase_stock'.tr()}: ${product.quantity})',
                              ),

                              // Product list
                              Expanded(
                                child: purchaseProvider
                                        .selectedProducts.isNotEmpty
                                    ? SingleChildScrollView(
                                        child: _buildSelectedProductsTable(
                                            context, purchaseProvider),
                                      )
                                    : Center(
                                        child: Text(
                                          'purchase_no_products_added'.tr(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                  color: Colors.grey.shade600),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      )
                : Center(
                    child: Text(
                      'purchase_select_vendor_to_continue'.tr(),
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedProductsTable(
      BuildContext context, PurchaseProvider provider) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3), // Product name
        1: FlexColumnWidth(2), // Price
        2: FlexColumnWidth(2), // Quantity
        3: FlexColumnWidth(1), // Actions
      },
      border: TableBorder.all(
        color: Colors.grey.shade300,
        width: 1,
        style: BorderStyle.solid,
      ),
      children: [
        // Header row
        TableRow(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
          ),
          children: [
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  'product'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  'price'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  'quantity'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  '',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        // Product rows
        ...provider.selectedProducts.entries.map((entry) {
          final product = entry.key;
          final quantity = entry.value;
          final price = provider.customPrices[product] ?? product.price;
          final quantityController =
              TextEditingController(text: quantity.toString());
          final priceController = TextEditingController(text: price.toString());

          return TableRow(
            children: [
              // Product name
              TableCell(
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  child: Text(product.productName),
                ),
              ),
              // Price
              TableCell(
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  child: CustomizedInputField(
                    controller: priceController,
                    labelText: '',
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      final newPrice = num.tryParse(value) ?? price;
                      if (newPrice != price) {
                        provider.setCustomPrice(product, newPrice);
                      }
                    },
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty ||
                          (num.tryParse(value) ?? -1) < 0) {
                        return 'purchase_invalid_value'.tr();
                      }
                      return null;
                    },
                  ),
                ),
              ),
              // Quantity
              TableCell(
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  child: CustomizedInputField(
                    controller: quantityController,
                    labelText: '',
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final newQuantity = num.tryParse(value) ?? quantity;
                      if (newQuantity != quantity) {
                        provider.setProductQuantity(product, newQuantity);
                      }
                    },
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty ||
                          (num.tryParse(value) ?? 0) <= 0) {
                        return 'purchase_invalid_value'.tr();
                      }
                      return null;
                    },
                  ),
                ),
              ),
              // Delete action
              TableCell(
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  child: IconButton(
                    icon: Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => provider.removeProduct(product),
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildTotalsSection(BuildContext context, PurchaseProvider provider) {
    final theme = Theme.of(context);
    final subtotal = provider.getTotal();
    final discount = provider.discount;
    final finalTotal = provider.getFinalTotal();

    return Column(
      children: [
        _buildTotalRow(
            'purchase_subtotal'.tr(), numberFormatter.format(subtotal), theme),
        Divider(),
        _buildTotalRow(
            'discount'.tr(), '- ${numberFormatter.format(discount)}', theme,
            color: Colors.orange.shade700),
        Divider(),
        _buildTotalRow('purchase_final_total'.tr(),
            numberFormatter.format(finalTotal), theme,
            isBold: true, color: theme.colorScheme.primary),
      ],
    );
  }

  Widget _buildTotalRow(String label, String value, ThemeData theme,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? theme.textTheme.bodyLarge?.color,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }
}
