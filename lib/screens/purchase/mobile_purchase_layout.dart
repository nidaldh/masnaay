import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:provider/provider.dart';

class MobilePurchaseLayout extends StatelessWidget {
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

  const MobilePurchaseLayout({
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
  Widget build(BuildContext context) {
    final contactProvider = Provider.of<ContactProvider>(context);
    final purchaseProvider = Provider.of<PurchaseProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Vendor Selection ---
              Text(
                'اختيار المورد',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: Sizes.height_8),
              // Vendor Autocomplete
              ContactAutocomplete(
                contactTypeToAdd: ContactType.vendor,
                selectedContact: selectedVendor,
                onContactSelected: onVendorSelected,
                labelText: 'ابحث عن مورد...',
                hintText: 'أدخل اسم المورد',
              ),
              SizedBox(height: Sizes.height_16),

              // Toggle for purchase without products
              SwitchListTile(
                title: Text(
                  'فاتورة بدون منتجات',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'تفعيل هذا الخيار لإنشاء فاتورة بدون إضافة منتجات',
                  style: TextStyle(fontSize: 12),
                ),
                value: withoutProducts,
                onChanged: onWithoutProductsChanged,
                activeColor: Theme.of(context).colorScheme.primary,
              ),
              SizedBox(height: Sizes.height_8),

              SizedBox(height: Sizes.height_24),

              // --- Purchase Form Elements ---
              if (selectedVendor != null) ...[
                // --- Product Selection ---
                if (!withoutProducts) ...[
                  Text(
                    'إضافة منتجات',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: Sizes.height_8),
                  ProductAutocompleteField<ProductModel>(
                    searchController: productSearchController,
                    onSelected: (product) {
                      if (product != null) {
                        // Convert ProductModel to PurchaseProductModel
                        final purchaseProduct = PurchaseProductModel(
                          productId: product.id,
                          productName: product.name,
                          // Use costPrice or fallback to salePrice
                          price: (product.costPrice != null &&
                                  product.costPrice! > 0)
                              ? product.costPrice!
                              : product.salePrice,
                          quantity: 1, // Default quantity when adding
                        );
                        purchaseProvider.addProduct(purchaseProduct);
                        productSearchController
                            .clear(); // Clear after selection
                        FocusScope.of(context).unfocus(); // Hide keyboard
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

                  // --- Selected Products List ---
                  if (purchaseProvider.selectedProducts.isNotEmpty)
                    _buildSelectedProductsList(context, purchaseProvider)
                  else
                    Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
                      child: Center(
                          child: Text('لم يتم إضافة منتجات بعد.',
                              style: TextStyle(color: Colors.grey.shade600))),
                    ),
                ] else ...[
                  // Display message when in "without products" mode
                  Container(
                    padding:
                        EdgeInsets.symmetric(vertical: Sizes.paddingAll_20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'تم تفعيل وضع الفاتورة بدون منتجات',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: Sizes.height_8),
                        // Manual total input field
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: Sizes.paddingAll_16,
                            vertical: Sizes.paddingAll_8,
                          ),
                          child: CustomizedInputField(
                            controller: manualTotalController,
                            labelText: 'المجموع النهائي',
                            keyboardType:
                                TextInputType.numberWithOptions(decimal: true),
                            validator: (value) {
                              if (value == null ||
                                  value.isEmpty ||
                                  double.tryParse(value) == null) {
                                return 'يرجى إدخال قيمة صحيحة';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: Sizes.height_24),

                // --- Date Selection ---
                Text(
                  'تاريخ الفاتورة',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: Sizes.height_8),
                DateDropdowns(
                  selectedDay: selectedDate.day,
                  selectedMonth: selectedDate.month,
                  selectedYear: selectedDate.year,
                  onDayChanged: onDayChanged,
                  onMonthChanged: onMonthChanged,
                  onYearChanged: onYearChanged,
                ),
                SizedBox(height: Sizes.height_16),

                // --- Notes ---
                CustomizedInputField(
                  controller: notesController,
                  labelText: withoutProducts
                      ? 'ملاحظات (مطلوبة)'
                      : 'ملاحظات (اختياري)',
                  maxLines: 3,
                  validator: (value) {
                    if (withoutProducts && (value == null || value.isEmpty)) {
                      return 'الملاحظات مطلوبة عند إنشاء فاتورة بدون منتجات';
                    }
                    return null;
                  },
                ),
                SizedBox(height: Sizes.height_16),

                // --- Discount ---
                CustomizedInputField(
                  controller: discountController,
                  labelText: 'الخصم',
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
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

                // --- Totals ---
                if (!withoutProducts)
                  _buildTotalsSection(context, purchaseProvider),
                SizedBox(height: Sizes.height_32),

                // --- Submit Button ---
                Center(
                  child: ElevatedButton.icon(
                    icon: isSubmitting
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Icon(Icons.save),
                    label:
                        Text(isSubmitting ? 'جاري الحفظ...' : 'حفظ الفاتورة'),
                    onPressed: isSubmitting ? null : onSubmit,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_32,
                          vertical: Sizes.paddingAll_16),
                      textStyle: TextStyle(
                          fontSize: Sizes.textSize_16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ] else ...[
                Padding(
                  padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_20),
                  child: Center(
                    // Center the placeholder text
                    child: Text(
                      'يرجى اختيار مورد لعرض باقي النموذج.',
                      style: TextStyle(color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ]
              // --- End Purchase Form Elements ---
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedProductsList(
      BuildContext context, PurchaseProvider provider) {
    final theme = Theme.of(context);
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: provider.selectedProducts.length,
      separatorBuilder: (_, __) => Divider(height: Sizes.height_10),
      itemBuilder: (context, index) {
        final product = provider.selectedProducts.keys.elementAt(index);
        final quantity = provider.selectedProducts[product]!;
        final price = provider.customPrices[product] ?? product.price;
        final quantityController =
            TextEditingController(text: quantity.toString());
        final priceController = TextEditingController(text: price.toString());

        return ListTile(
          title: Text(product.productName),
          subtitle: Row(
            children: <Widget>[
              Expanded(
                child: CustomizedInputField(
                  controller: quantityController,
                  labelText: 'الكمية',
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
              SizedBox(width: Sizes.width_8),
              Expanded(
                child: CustomizedInputField(
                  controller: priceController,
                  labelText: 'السعر',
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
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
            ],
          ),
          trailing: IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => provider.removeProduct(product),
          ),
        );
      },
    );
  }

  Widget _buildTotalsSection(BuildContext context, PurchaseProvider provider) {
    final theme = Theme.of(context);
    final subtotal = provider.getTotal();
    final discount = provider.discount;
    final finalTotal = provider.getFinalTotal();

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          children: [
            _buildTotalRow(
                'المجموع الفرعي:', numberFormatter.format(subtotal), theme),
            Divider(),
            _buildTotalRow(
                'الخصم:', '- ${numberFormatter.format(discount)}', theme,
                color: Colors.orange.shade700),
            Divider(),
            _buildTotalRow(
                'المجموع النهائي:', numberFormatter.format(finalTotal), theme,
                isBold: true, color: theme.colorScheme.primary),
          ],
        ),
      ),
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
