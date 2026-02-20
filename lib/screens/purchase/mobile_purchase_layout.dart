import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class MobilePurchaseLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final ContactModel? selectedVendor;
  final Function(ContactModel?) onVendorSelected;
  final TextEditingController productSearchController;
  final TextEditingController notesController;
  final DateTime selectedDate;
  final Function(DateTime?) onDateChanged;

  final VoidCallback onSubmit;
  final bool isSubmitting;

  const MobilePurchaseLayout({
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
  Widget build(BuildContext context) {
    final purchaseProvider = Provider.of<PurchaseProvider>(context);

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
                'اختيار المورد'.tr(),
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
                labelText: 'ابحث عن مورد...'.tr(),
                hintText: 'أدخل اسم المورد'.tr(),
              ),
              SizedBox(height: Sizes.height_16),

              // Toggle for purchase without products
              SwitchListTile(
                title: Text(
                  'فاتورة بدون منتجات'.tr(),
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'تفعيل هذا الخيار لإنشاء فاتورة بدون إضافة منتجات'.tr(),
                  style: TextStyle(fontSize: Sizes.textSize_12),
                ),
                value: !purchaseProvider.hasProducts,
                onChanged: (value) {
                  purchaseProvider.toggleHasProducts(value);
                },
                activeColor: Theme.of(context).colorScheme.primary,
              ),
              SizedBox(height: Sizes.height_8),

              SizedBox(height: Sizes.height_24),

              // --- Purchase Form Elements ---
              if (selectedVendor != null) ...[
                // --- Product Selection ---
                if (purchaseProvider.hasProducts) ...[
                  Text(
                    'إضافة منتجات'.tr(),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: Sizes.height_8),
                  ProductAutocompleteField<ProductModel>(
                    searchController: productSearchController,
                    onSelected: (product) {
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
                      productSearchController.clear(); // Clear after selection
                      FocusScope.of(context).unfocus(); // Hide keyboard
                    },
                    displayStringForOption: (product) =>
                        '${product.name} (المخزون: ${product.quantity})'.tr(),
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
                          child: Text('لم يتم إضافة منتجات بعد.'.tr(),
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
                          size: Sizes.iconSize_48,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'تم تفعيل وضع الفاتورة بدون منتجات'.tr(),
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
                            controller: purchaseProvider.totalController,
                            labelText: 'المجموع النهائي'.tr(),
                            keyboardType:
                                TextInputType.numberWithOptions(decimal: true),
                            validator: (value) {
                              if (value == null ||
                                  value.isEmpty ||
                                  double.tryParse(value) == null) {
                                return 'يرجى إدخال قيمة صحيحة'.tr();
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
                  'تاريخ الفاتورة'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: Sizes.height_8),
                DateDropdowns(
                  selectedDate: selectedDate,
                  onDateChanged: onDateChanged,
                ),
                SizedBox(height: Sizes.height_16),

                // --- Notes ---
                CustomizedInputField(
                  controller: notesController,
                  labelText: !purchaseProvider.hasProducts
                      ? 'ملاحظات (مطلوبة)'.tr()
                      : 'ملاحظات (اختياري)'.tr(),
                  maxLines: 3,
                  validator: (value) {
                    if (!purchaseProvider.hasProducts &&
                        (value == null || value.isEmpty)) {
                      return 'الملاحظات مطلوبة عند إنشاء فاتورة بدون منتجات'
                          .tr();
                    }
                    return null;
                  },
                ),
                SizedBox(height: Sizes.height_16),

                CustomizedInputField(
                  controller: purchaseProvider.discountController,
                  labelText: 'الخصم'.tr(),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  onChanged: (value) {
                    purchaseProvider
                        .notifyListeners(); // Notify listeners on change
                  },
                  validator: (value) {
                    if (value != null &&
                        value.isNotEmpty &&
                        double.tryParse(value) == null) {
                      return 'قيمة الخصم غير صالحة'.tr();
                    }
                    return null;
                  },
                ),
                SizedBox(height: Sizes.height_16),

                // --- Totals ---
                if (purchaseProvider.hasProducts)
                  _buildTotalsSection(context, purchaseProvider),
                SizedBox(height: Sizes.height_32),

                // --- Submit Button ---
                Center(
                  child: ElevatedButton.icon(
                    icon: isSubmitting
                        ? SizedBox(
                            width: Sizes.iconSize_20,
                            height: Sizes.iconSize_20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Icon(Icons.save),
                    label: Text(isSubmitting
                        ? 'جاري الحفظ...'.tr()
                        : 'حفظ الفاتورة'.tr()),
                    onPressed: isSubmitting ? null : onSubmit,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_32,
                          vertical: Sizes.paddingAll_16),
                      textStyle: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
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
                      'يرجى اختيار مورد لعرض باقي النموذج.'.tr(),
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
                  labelText: 'الكمية'.tr(),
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
                      return 'غير صالح'.tr();
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(width: Sizes.width_8),
              Expanded(
                child: CustomizedInputField(
                  controller: priceController,
                  labelText: 'السعر'.tr(),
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
                      return 'غير صالح'.tr();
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
            _buildTotalRow('المجموع الفرعي:'.tr(),
                numberFormatter.format(subtotal), theme),
            Divider(),
            _buildTotalRow(
                'الخصم:'.tr(), '- ${numberFormatter.format(discount)}', theme,
                color: Colors.orange.shade700),
            Divider(),
            _buildTotalRow('المجموع النهائي:'.tr(),
                numberFormatter.format(finalTotal), theme,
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
