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
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:provider/provider.dart';

class DesktopReturnLayout extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController productSearchController;
  final TextEditingController notesController;
  final TextEditingController discountController;
  final DateTime selectedDate;
  final Function(DateTime?) onDateChanged;
  final VoidCallback onSubmit;
  final bool isSubmitting;

  const DesktopReturnLayout({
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
  State<DesktopReturnLayout> createState() => _DesktopReturnLayoutState();
}

class _DesktopReturnLayoutState extends State<DesktopReturnLayout> {
  @override
  Widget build(BuildContext context) {
    final returnProvider = Provider.of<ReturnProvider>(context);

    return Padding(
      padding: ResponsiveUtils.getPaddingForScreenType(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left panel - Return setup and summary
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              child: Form(
                key: widget.formKey,
                child: Column(
                  children: [
                    // Return Type and Contact Selection Card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'إعداد المرتجع',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: Sizes.height_16),

                            // Return Type Selector
                            ReturnTypeSelector(
                              selectedType: returnProvider.returnType,
                              onTypeChanged: returnProvider.setReturnType,
                            ),

                            SizedBox(height: Sizes.height_16),

                            // Contact Selection
                            ContactAutocomplete(
                              contactTypeToAdd: returnProvider.returnType ==
                                      ReturnType.customer
                                  ? ContactType.customer
                                  : ContactType.vendor,
                              selectedContact: returnProvider.selectedContact,
                              onContactSelected:
                                  returnProvider.setSelectedContact,
                              labelText: returnProvider.returnType ==
                                      ReturnType.customer
                                  ? 'ابحث عن عميل...'
                                  : 'ابحث عن مورد...',
                              hintText: returnProvider.returnType ==
                                      ReturnType.customer
                                  ? 'أدخل اسم العميل'
                                  : 'أدخل اسم المورد',
                            ),

                            SizedBox(height: Sizes.height_16),

                            // Return Method Selector
                            ReturnMethodSelector(
                              isNoteOnly: returnProvider.isNoteOnly,
                              onMethodChanged: returnProvider.setNoteOnly,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: Sizes.height_16),

                    // Return Details Card (only show if contact is selected)
                    if (returnProvider.selectedContact != null) ...[
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'تفاصيل المرتجع',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: Sizes.height_16),

                              // Date Selection
                              Text('تاريخ المرتجع'),
                              SizedBox(height: Sizes.height_8),
                              DateDropdowns(
                                selectedDate: widget.selectedDate,
                                onDateChanged: widget.onDateChanged,
                              ),
                              SizedBox(height: Sizes.height_16),

                              // Notes
                              CustomizedInputField(
                                controller: widget.notesController,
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

                              // Manual total for note-only returns
                              if (returnProvider.isNoteOnly) ...[
                                SizedBox(height: Sizes.height_16),
                                CustomizedInputField(
                                  controller: returnProvider.totalController,
                                  labelText: 'المجموع النهائي',
                                  keyboardType: TextInputType.numberWithOptions(
                                      decimal: true),
                                  validator: (value) {
                                    if (value == null ||
                                        value.isEmpty ||
                                        double.tryParse(value) == null) {
                                      return 'يرجى إدخال قيمة صحيحة';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: Sizes.height_16),

                      // Summary Card
                      if (!returnProvider.isNoteOnly ||
                          returnProvider.totalController.text.isNotEmpty)
                        ReturnSummaryCard(returnProvider: returnProvider),

                      SizedBox(height: Sizes.height_16),

                      // Submit Button
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: widget.isSubmitting
                                      ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white))
                                      : Icon(Icons.assignment_return),
                                  label: Text(widget.isSubmitting
                                      ? 'جاري الحفظ...'
                                      : 'حفظ المرتجع'),
                                  onPressed: widget.isSubmitting
                                      ? null
                                      : widget.onSubmit,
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

          // Right panel - Products Management
          Expanded(
            flex: 8,
            child: returnProvider.selectedContact != null
                ? !returnProvider.isNoteOnly
                    ? Card(
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'منتجات المرتجع',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: Sizes.height_16),

                              // Product Search
                              ProductAutocompleteField<ProductModel>(
                                searchController:
                                    widget.productSearchController,
                                onSelected: (product) {
                                  final returnProduct = ReturnProductModel(
                                    productId: product.id.toString(),
                                    productName: product.name,
                                    unitPrice: product.salePrice,
                                    quantity: 1,
                                  );
                                  returnProvider.addProduct(returnProduct);
                                  widget.productSearchController.clear();
                                  FocusScope.of(context).unfocus();
                                },
                                displayStringForOption: (product) =>
                                    '${product.name} (المخزون: ${product.quantity})',
                              ),
                              SizedBox(height: Sizes.height_16),

                              // Product list
                              Expanded(
                                child: returnProvider
                                        .selectedProducts.isNotEmpty
                                    ? ListView.separated(
                                        itemCount: returnProvider
                                            .selectedProducts.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(height: Sizes.height_8),
                                        itemBuilder: (context, index) {
                                          final product = returnProvider
                                              .selectedProducts.keys
                                              .elementAt(index);
                                          return ReturnProductCard(
                                            product: product,
                                            quantity: returnProvider
                                                .selectedProducts[product]!,
                                            price: returnProvider
                                                    .customPrices[product] ??
                                                product.unitPrice,
                                            onQuantityChanged: (quantity) =>
                                                returnProvider
                                                    .setProductQuantity(
                                                        product, quantity),
                                            onPriceChanged: (price) =>
                                                returnProvider.setCustomPrice(
                                                    product, price),
                                            onRemove: () => returnProvider
                                                .removeProduct(product),
                                            validationMessage: returnProvider
                                                .validationMessages[product],
                                          );
                                        },
                                      )
                                    : Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.assignment_return_outlined,
                                              size: 64,
                                              color: Colors.grey.shade400,
                                            ),
                                            SizedBox(height: Sizes.height_16),
                                            Text(
                                              'لم يتم إضافة منتجات بعد',
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            SizedBox(height: Sizes.height_8),
                                            Text(
                                              'ابحث عن منتج وأضفه للمرتجع',
                                              style: TextStyle(
                                                  color: Colors.grey.shade600),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.note_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            SizedBox(height: Sizes.height_16),
                            Text(
                              'تم تفعيل وضع المرتجع بملاحظة فقط',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: Sizes.height_8),
                            Text(
                              'يرجى إدخال المبلغ والملاحظات في القسم الأيسر',
                              style: TextStyle(color: Colors.grey.shade600),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                : Center(
                    child: Text(
                      'يرجى اختيار جهة اتصال لعرض باقي النموذج.',
                      style: TextStyle(color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
