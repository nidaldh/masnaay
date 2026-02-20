import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import '../../models/contact_model.dart';
import '../../models/product/product_model.dart';
import '../../widgets/customized_input_field.dart';
import '../../widgets/common/contact_autocomplete.dart';
import '../../widgets/sales/product_autocomplete_field.dart';
import '../../widgets/sales/date_dropdowns.dart';
import '../../widgets/barcode_scanner_dialog.dart';
import '../../widgets/common/error_display.dart';
import '../../widgets/reservation/index.dart';

class MobileReservationForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final bool isEditing;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic> formErrors;
  final TextEditingController productSearchController;
  final TextEditingController quantityController;
  final TextEditingController notesController;
  final TextEditingController priceController;
  final ProductModel? selectedProduct;
  final ContactModel? selectedContact;
  final DateTime? startDate;
  final DateTime? endDate;
  final double totalPrice;
  final Function(ProductModel?) onProductSelected;
  final Function(ContactModel?) onContactSelected;
  final Function(String) onBarcodeDetected;
  final Function(DateTime?) onStartDateChanged;
  final Function(DateTime?) onEndDateChanged;
  final VoidCallback onSubmit;
  final bool showPaymentOptions;

  const MobileReservationForm({
    super.key,
    required this.formKey,
    required this.isEditing,
    required this.isLoading,
    this.error,
    required this.formErrors,
    required this.productSearchController,
    required this.quantityController,
    required this.notesController,
    required this.priceController,
    required this.totalPrice,
    this.selectedProduct,
    this.selectedContact,
    this.startDate,
    this.endDate,
    required this.onProductSelected,
    required this.onContactSelected,
    required this.onBarcodeDetected,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onSubmit,
    this.showPaymentOptions = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null) ...[
              ErrorDisplay(error: error!),
              SizedBox(height: Sizes.height_16),
            ],

            // Product Selection
            if (isEditing && selectedProduct != null)
              Padding(
                padding: EdgeInsets.symmetric(vertical: Sizes.vertical_8),
                child: Text(
                  'المنتج: ${selectedProduct!.name} (ID: ${selectedProduct!.id}) - لا يمكن تعديله حالياً',
                  style: textTheme.titleMedium,
                ),
              ),

            if (selectedProduct != null)
              ProductInfoCard(
                product: selectedProduct!,
                onChangeProduct:
                    isEditing ? null : () => onProductSelected(null),
                isEditing: isEditing,
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ProductAutocompleteField(
                      searchController: productSearchController,
                      onSelected: onProductSelected,
                      displayStringForOption: (product) => product.name,
                      filterOption: (product, query) =>
                          product.name
                              .toLowerCase()
                              .contains(query.toLowerCase()) ||
                          product.id.toString().contains(query),
                      selectedProduct: selectedProduct,
                    ),
                  ),
                  SizedBox(width: Sizes.width_8),
                  Padding(
                    padding: EdgeInsets.only(top: Sizes.paddingTop_8),
                    child: BarcodeScannerIconButton(
                      onBarcodeDetected: onBarcodeDetected,
                    ),
                  ),
                ],
              ),

            if (formErrors.containsKey('product_id'))
              Padding(
                padding: EdgeInsets.only(top: Sizes.paddingTop_8),
                child: Text(
                  formErrors['product_id'] is List
                      ? formErrors['product_id'].join(', ')
                      : formErrors['product_id'].toString(),
                  style:
                      TextStyle(color: Colors.red, fontSize: Sizes.textSize_12),
                ),
              ),

            SizedBox(height: Sizes.height_16),

            // Customer Selection
            ContactAutocomplete(
              contactTypeToAdd: ContactType.customer,
              selectedContact: selectedContact,
              onContactSelected: onContactSelected,
              labelText: 'ابحث عن عميل...',
              hintText: 'أدخل اسم العميل',
            ),

            if (formErrors.containsKey('contact_id'))
              Padding(
                padding: EdgeInsets.only(top: Sizes.paddingTop_8),
                child: Text(
                  formErrors['contact_id'] is List
                      ? formErrors['contact_id'].join(', ')
                      : formErrors['contact_id'].toString(),
                  style:
                      TextStyle(color: Colors.red, fontSize: Sizes.textSize_12),
                ),
              ),

            SizedBox(height: Sizes.height_16),

            // Quantity Input
            CustomizedInputField(
              controller: quantityController,
              labelText: 'الكمية',
              keyboardType: TextInputType.number,
              errorText: formErrors.containsKey('quantity')
                  ? (formErrors['quantity'] is List
                      ? formErrors['quantity'].join(', ')
                      : formErrors['quantity'].toString())
                  : null,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال الكمية';
                }
                if (int.tryParse(value) == null || int.parse(value) <= 0) {
                  return 'الرجاء إدخال كمية صحيحة أكبر من صفر';
                }
                return null;
              },
            ),

            SizedBox(height: Sizes.height_16),

            // Price Input
            CustomizedInputField(
              controller: priceController,
              labelText: 'سعر الحجز',
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              errorText: formErrors.containsKey('price')
                  ? (formErrors['price'] is List
                      ? formErrors['price'].join(', ')
                      : formErrors['price'].toString())
                  : null,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال سعر الحجز';
                }
                if (double.tryParse(value) == null || double.parse(value) < 0) {
                  return 'الرجاء إدخال سعر صحيح';
                }
                return null;
              },
            ),

            // Total Price Display
            PriceSummary(totalPrice: totalPrice),

            SizedBox(height: Sizes.height_16),

            // Date Selection
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تاريخ البداية (مطلوب)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: startDate == null ? Colors.red : null,
                  ),
                ),
                SizedBox(height: Sizes.height_8),
                DateDropdowns(
                  title: '',
                  selectedDay: startDate?.day,
                  selectedMonth: startDate?.month,
                  selectedYear: startDate?.year,
                  onDayChanged: (day) {
                    if (startDate == null) {
                      final now = DateTime.now();
                      onStartDateChanged(
                          DateTime(now.year, now.month, day ?? 1));
                    } else if (day != null) {
                      onStartDateChanged(DateTime(
                        startDate!.year,
                        startDate!.month,
                        day,
                      ));
                    }
                  },
                  onMonthChanged: (month) {
                    if (startDate == null) {
                      final now = DateTime.now();
                      onStartDateChanged(
                          DateTime(now.year, month ?? 1, now.day));
                    } else if (month != null) {
                      onStartDateChanged(DateTime(
                        startDate!.year,
                        month,
                        startDate!.day,
                      ));
                    }
                  },
                  onYearChanged: (year) {
                    if (startDate == null) {
                      final now = DateTime.now();
                      onStartDateChanged(
                          DateTime(year ?? now.year, now.month, now.day));
                    } else if (year != null) {
                      onStartDateChanged(DateTime(
                        year,
                        startDate!.month,
                        startDate!.day,
                      ));
                    }
                  },
                ),
                if (formErrors.containsKey('reservation_start_date'))
                  Padding(
                    padding: EdgeInsets.only(top: Sizes.paddingTop_8),
                    child: Text(
                      formErrors['reservation_start_date'] is List
                          ? formErrors['reservation_start_date'].join(', ')
                          : formErrors['reservation_start_date'].toString(),
                      style: TextStyle(
                          color: Colors.red, fontSize: Sizes.textSize_12),
                    ),
                  ),
              ],
            ),

            SizedBox(height: Sizes.height_16),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تاريخ النهاية (مطلوب)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: endDate == null ? Colors.red : null,
                  ),
                ),
                SizedBox(height: Sizes.height_8),
                DateDropdowns(
                  title: '',
                  selectedDay: endDate?.day,
                  selectedMonth: endDate?.month,
                  selectedYear: endDate?.year,
                  onDayChanged: (day) {
                    if (endDate == null) {
                      final baseDate = startDate ?? DateTime.now();
                      final suggestedEndDate =
                          baseDate.add(const Duration(days: 1));
                      onEndDateChanged(DateTime(suggestedEndDate.year,
                          suggestedEndDate.month, day ?? suggestedEndDate.day));
                    } else if (day != null) {
                      onEndDateChanged(DateTime(
                        endDate!.year,
                        endDate!.month,
                        day,
                      ));
                    }
                  },
                  onMonthChanged: (month) {
                    if (endDate == null) {
                      final baseDate = startDate ?? DateTime.now();
                      final suggestedEndDate =
                          baseDate.add(const Duration(days: 1));
                      onEndDateChanged(DateTime(
                          suggestedEndDate.year,
                          month ?? suggestedEndDate.month,
                          suggestedEndDate.day));
                    } else if (month != null) {
                      onEndDateChanged(DateTime(
                        endDate!.year,
                        month,
                        endDate!.day,
                      ));
                    }
                  },
                  onYearChanged: (year) {
                    if (endDate == null) {
                      final baseDate = startDate ?? DateTime.now();
                      final suggestedEndDate =
                          baseDate.add(const Duration(days: 1));
                      onEndDateChanged(DateTime(year ?? suggestedEndDate.year,
                          suggestedEndDate.month, suggestedEndDate.day));
                    } else if (year != null) {
                      onEndDateChanged(DateTime(
                        year,
                        endDate!.month,
                        endDate!.day,
                      ));
                    }
                  },
                ),
                if (formErrors.containsKey('reservation_end_date'))
                  Padding(
                    padding: EdgeInsets.only(top: Sizes.paddingTop_8),
                    child: Text(
                      formErrors['reservation_end_date'] is List
                          ? formErrors['reservation_end_date'].join(', ')
                          : formErrors['reservation_end_date'].toString(),
                      style: TextStyle(
                          color: Colors.red, fontSize: Sizes.textSize_12),
                    ),
                  ),
              ],
            ),

            SizedBox(height: Sizes.height_16),

            // Notes Input
            CustomizedInputField(
              controller: notesController,
              labelText: 'ملاحظات (اختياري)',
              maxLines: 3,
              keyboardType: TextInputType.multiline,
              errorText: formErrors.containsKey('notes')
                  ? (formErrors['notes'] is List
                      ? formErrors['notes'].join(', ')
                      : formErrors['notes'].toString())
                  : null,
            ),

            SizedBox(height: Sizes.height_24),

            // Submit Button
            ReservationSubmitButton(
              isLoading: isLoading,
              showPaymentOptions: showPaymentOptions,
              onSubmit: onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
