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

class DesktopPurchaseLayout extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final ContactModel? selectedVendor;
  final Function(ContactModel?) onVendorSelected;
  final TextEditingController productSearchController;
  final TextEditingController notesController;
  final TextEditingController discountController;
  final TextEditingController manualTotalController;
  final DateTime selectedDate;
  final Function(int?) onDayChanged;
  final Function(int?) onMonthChanged;
  final Function(int?) onYearChanged;
  final VoidCallback onSubmit;
  final bool isSubmitting;
  final bool withoutProducts;
  final Function(bool) onWithoutProductsChanged;

  const DesktopPurchaseLayout({
    Key? key,
    required this.formKey,
    required this.selectedVendor,
    required this.onVendorSelected,
    required this.productSearchController,
    required this.notesController,
    required this.discountController,
    required this.manualTotalController,
    required this.selectedDate,
    required this.onDayChanged,
    required this.onMonthChanged,
    required this.onYearChanged,
    required this.onSubmit,
    required this.isSubmitting,
    required this.withoutProducts,
    required this.onWithoutProductsChanged,
  }) : super(key: key);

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
                              'اختيار المورد',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: Sizes.height_16),
                            ContactAutocomplete(
                              contactTypeToAdd: ContactType.vendor,
                              selectedContact: widget.selectedVendor,
                              onContactSelected: widget.onVendorSelected,
                              labelText: 'ابحث عن مورد...',
                              hintText: 'أدخل اسم المورد',
                            ),
                            SizedBox(height: Sizes.height_16),
                            // Purchase type toggle
                            SwitchListTile(
                              title: Text(
                                'فاتورة بدون منتجات',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'تفعيل هذا الخيار لإنشاء فاتورة بدون إضافة منتجات',
                                style: TextStyle(fontSize: 12),
                              ),
                              value: widget.withoutProducts,
                              onChanged: widget.onWithoutProductsChanged,
                              activeColor:
                                  Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: Sizes.height_16),

                    // Invoice Date Card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تاريخ الفاتورة',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: Sizes.height_16),
                            DateDropdowns(
                              selectedDay: widget.selectedDate.day,
                              selectedMonth: widget.selectedDate.month,
                              selectedYear: widget.selectedDate.year,
                              onDayChanged: widget.onDayChanged,
                              onMonthChanged: widget.onMonthChanged,
                              onYearChanged: widget.onYearChanged,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: Sizes.height_16),

                    // Totals Section
                    if (widget.selectedVendor != null &&
                        (purchaseProvider.selectedProducts.isNotEmpty ||
                            widget.withoutProducts))
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ملخص الفاتورة',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: Sizes.height_16),
                              widget.withoutProducts
                                  ? _buildManualTotalSection(context)
                                  : _buildTotalsSection(
                                      context, purchaseProvider),
                            ],
                          ),
                        ),
                      ),

                    if (widget.selectedVendor != null) ...[
                      SizedBox(height: Sizes.height_16),

                      // Additional Info Card
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'معلومات إضافية',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: Sizes.height_16),
                              CustomizedInputField(
                                controller: widget.discountController,
                                labelText: 'الخصم',
                                keyboardType: TextInputType.numberWithOptions(
                                    decimal: true),
                                validator: (value) {
                                  if (value != null &&
                                      value.isNotEmpty &&
                                      double.tryParse(value) == null) {
                                    return 'قيمة الخصم غير صالحة';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: Sizes.height_16),
                              CustomizedInputField(
                                controller: widget.notesController,
                                labelText: widget.withoutProducts
                                    ? 'ملاحظات (مطلوبة)'
                                    : 'ملاحظات (اختياري)',
                                maxLines: 3,
                                validator: (value) {
                                  if (widget.withoutProducts &&
                                      (value == null || value.isEmpty)) {
                                    return 'الملاحظات مطلوبة عند إنشاء فاتورة بدون منتجات';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: Sizes.height_16),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: widget.isSubmitting
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : Icon(Icons.save),
                          label: Text(widget.isSubmitting
                              ? 'جاري الحفظ...'
                              : 'حفظ الفاتورة'),
                          onPressed:
                              widget.isSubmitting ? null : widget.onSubmit,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                vertical: Sizes.paddingAll_16),
                            textStyle: TextStyle(
                                fontSize: Sizes.textSize_16,
                                fontWeight: FontWeight.bold),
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

          // Right panel - Products Cart
          Expanded(
            flex: 8,
            child: widget.selectedVendor != null
                ? widget.withoutProducts
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            SizedBox(height: Sizes.height_16),
                            Text(
                              'تم تفعيل وضع الفاتورة بدون منتجات',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: Sizes.height_8),
                            Text(
                              'يرجى إدخال المبلغ الإجمالي والملاحظات في القسم الأيسر',
                              style: TextStyle(color: Colors.grey.shade600),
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
                                'منتجات الفاتورة',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: Sizes.height_16),
                              ProductAutocompleteField<ProductModel>(
                                searchController: widget.productSearchController,
                                onSelected: (product) {
                                  if (product != null) {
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
                                  }
                                },
                                displayStringForOption: (product) =>
                                    '${product.name} (المخزون: ${product.quantity})',
                                filterOption: (product, query) =>
                                    product.name
                                        .toLowerCase()
                                        .contains(query.toLowerCase()) ||
                                    product.id.toString().contains(query),
                              ),
                              SizedBox(height: Sizes.height_16),
                              
                              // Product list
                              Expanded(
                                child: purchaseProvider.selectedProducts.isNotEmpty
                                    ? SingleChildScrollView(
                                        child: _buildSelectedProductsTable(
                                            context, purchaseProvider),
                                      )
                                    : Center(
                                        child: Text(
                                          'لم يتم إضافة منتجات بعد.',
                                          style: TextStyle(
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
                      'يرجى اختيار مورد لعرض باقي النموذج.',
                      style: TextStyle(color: Colors.grey.shade600),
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
                  'المنتج',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  'السعر',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  'الكمية',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  '',
                  style: TextStyle(fontWeight: FontWeight.bold),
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
                        return 'غير صالح';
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
                        return 'غير صالح';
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
        }).toList(),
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
            'المجموع الفرعي:', numberFormatter.format(subtotal), theme),
        Divider(),
        _buildTotalRow('الخصم:', '- ${numberFormatter.format(discount)}', theme,
            color: Colors.orange.shade700),
        Divider(),
        _buildTotalRow(
            'المجموع النهائي:', numberFormatter.format(finalTotal), theme,
            isBold: true, color: theme.colorScheme.primary),
      ],
    );
  }

  Widget _buildManualTotalSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomizedInputField(
          controller: widget.manualTotalController,
          labelText: 'المجموع النهائي',
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (value == null ||
                value.isEmpty ||
                double.tryParse(value) == null) {
              return 'قيمة غير صالحة';
            }
            return null;
          },
        ),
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
