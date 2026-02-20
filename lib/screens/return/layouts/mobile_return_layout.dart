import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/models/return/return_product_model.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/screens/return/widgets/return_type_selector.dart';
import 'package:mahaly/screens/return/widgets/return_method_selector.dart';
import 'package:mahaly/screens/return/widgets/return_product_card.dart';
import 'package:mahaly/screens/return/widgets/return_summary_card.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:provider/provider.dart';

class MobileReturnLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController productSearchController;
  final TextEditingController notesController;
  final TextEditingController discountController;
  final DateTime selectedDate;
  final Function(DateTime?) onDateChanged;
  final VoidCallback onSubmit;
  final bool isSubmitting;

  const MobileReturnLayout({
    super.key,
    required this.formKey,
    required this.productSearchController,
    required this.notesController,
    required this.discountController,
    required this.selectedDate,
    required this.onDateChanged,
    required this.onSubmit,
    required this.isSubmitting,
  });

  @override
  Widget build(BuildContext context) {
    final returnProvider = Provider.of<ReturnProvider>(context);

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Return Type Selector
              ReturnTypeSelector(
                selectedType: returnProvider.returnType,
                onTypeChanged: returnProvider.setReturnType,
              ),

              SizedBox(height: Sizes.height_16),

              // Contact Selection
              Text(
                returnProvider.returnType == ReturnType.customer
                    ? 'اختيار العميل'
                    : 'اختيار المورد',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: Sizes.height_8),
              ContactAutocomplete(
                contactTypeToAdd:
                    returnProvider.returnType == ReturnType.customer
                        ? ContactType.customer
                        : ContactType.vendor,
                selectedContact: returnProvider.selectedContact,
                onContactSelected: returnProvider.setSelectedContact,
                labelText: returnProvider.returnType == ReturnType.customer
                    ? 'ابحث عن عميل...'
                    : 'ابحث عن مورد...',
                hintText: returnProvider.returnType == ReturnType.customer
                    ? 'أدخل اسم العميل'
                    : 'أدخل اسم المورد',
              ),

              SizedBox(height: Sizes.height_16),

              // Return Method Selector
              ReturnMethodSelector(
                isNoteOnly: returnProvider.isNoteOnly,
                onMethodChanged: returnProvider.setNoteOnly,
              ),

              SizedBox(height: Sizes.height_24),

              // Show form elements only if contact is selected
              if (returnProvider.selectedContact != null) ...[
                // Product Selection or Manual Total
                if (!returnProvider.isNoteOnly) ...[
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
                      // Convert ProductModel to ReturnProductModel
                      final returnProduct = ReturnProductModel(
                        productId: product.id.toString(),
                        productName: product.name,
                        unitPrice: product.salePrice,
                        quantity: 1, // Default quantity when adding
                      );
                      returnProvider.addProduct(returnProduct);
                      productSearchController.clear(); // Clear after selection
                      FocusScope.of(context).unfocus(); // Hide keyboard
                    },
                    displayStringForOption: (product) =>
                        '${product.name} (المخزون: ${product.quantity})',
                  ),
                  SizedBox(height: Sizes.height_16),

                  // Selected Products List
                  if (returnProvider.selectedProducts.isNotEmpty)
                    _buildSelectedProductsList(context, returnProvider)
                  else
                    Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
                      child: Center(
                          child: Text('لم يتم إضافة منتجات بعد.',
                              style: TextStyle(color: Colors.grey.shade600))),
                    ),
                ] else ...[
                  // Manual total input for note-only returns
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
                          Icons.note_outlined,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'تم تفعيل وضع المرتجع بملاحظة فقط',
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
                            controller: returnProvider.totalController,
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

                // Date Selection
                Text(
                  'تاريخ المرتجع',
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

                // Notes
                CustomizedInputField(
                  controller: notesController,
                  labelText: returnProvider.isNoteOnly
                      ? 'ملاحظات (مطلوبة)'
                      : 'ملاحظات (اختياري)',
                  maxLines: 3,
                  validator: (value) {
                    if (returnProvider.isNoteOnly &&
                        (value == null || value.isEmpty)) {
                      return 'الملاحظات مطلوبة عند إنشاء مرتجع بملاحظة فقط';
                    }
                    return null;
                  },
                ),
                SizedBox(height: Sizes.height_16),

                // Discount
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

                // Summary
                if (!returnProvider.isNoteOnly ||
                    returnProvider.totalController.text.isNotEmpty)
                  ReturnSummaryCard(returnProvider: returnProvider),

                SizedBox(height: Sizes.height_32),

                // Submit Button
                Center(
                  child: ElevatedButton.icon(
                    icon: isSubmitting
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Icon(Icons.assignment_return),
                    label: Text(isSubmitting ? 'جاري الحفظ...' : 'حفظ المرتجع'),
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
                    child: Text(
                      'يرجى اختيار جهة اتصال لعرض باقي النموذج.',
                      style: TextStyle(color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedProductsList(
      BuildContext context, ReturnProvider provider) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: provider.selectedProducts.length,
      separatorBuilder: (_, __) => SizedBox(height: Sizes.height_8),
      itemBuilder: (context, index) {
        final product = provider.selectedProducts.keys.elementAt(index);
        return ReturnProductCard(
          product: product,
          quantity: provider.selectedProducts[product]!,
          price: provider.customPrices[product] ?? product.unitPrice,
          onQuantityChanged: (quantity) =>
              provider.setProductQuantity(product, quantity),
          onPriceChanged: (price) => provider.setCustomPrice(product, price),
          onRemove: () => provider.removeProduct(product),
          validationMessage: provider.validationMessages[product],
        );
      },
    );
  }
}
