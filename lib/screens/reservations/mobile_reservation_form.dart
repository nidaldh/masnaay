import 'package:flutter/material.dart';
import '../../models/contact_model.dart';
import '../../models/product/product_model.dart';
import '../../widgets/customized_input_field.dart';
import '../../widgets/common/customer_autocomplete.dart';
import '../../widgets/sales/product_autocomplete_field.dart';
import '../../widgets/sales/date_dropdowns.dart';
import '../../widgets/barcode_scanner_dialog.dart';

class MobileReservationForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final bool isEditing;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic> formErrors; // Added formErrors parameter
  final TextEditingController productSearchController;
  final TextEditingController quantityController;
  final TextEditingController notesController;
  final TextEditingController priceController;
  final ProductModel? selectedProduct;
  final ContactModel? selectedContact;
  final DateTime? startDate;
  final DateTime? endDate;
  final double totalPrice;
  final Function(ProductModel) onProductSelected;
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
    required this.formErrors, // Added to constructor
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null) ...[
              Text(error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
            ],

            // Product Selection
            if (isEditing && selectedProduct != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  'المنتج: ${selectedProduct!.name} (ID: ${selectedProduct!.id}) - لا يمكن تعديله حالياً',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            if (!isEditing)
              Row(
                children: [
                  Expanded(
                    child: ProductAutocompleteField<ProductModel>(
                      searchController: productSearchController,
                      onSelected: (product) {
                        onProductSelected(product ??
                            ProductModel(
                              id: '',
                              name: '',
                              quantity: 0,
                              salePrice: 0,
                            ));
                      },
                      displayStringForOption: (product) => product.name,
                      filterOption: (product, query) =>
                          product.name
                              .toLowerCase()
                              .contains(query.toLowerCase()) ||
                          product.id.toString().contains(query),
                      selectedProduct: selectedProduct,
                    ),
                  ),
                  BarcodeScannerIconButton(
                    onBarcodeDetected: onBarcodeDetected,
                  ),
                ],
              ),
            // Display product error if any
            if (formErrors.containsKey('product_id'))
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  formErrors['product_id'] is List
                      ? formErrors['product_id'].join(', ')
                      : formErrors['product_id'].toString(),
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),

            const SizedBox(height: 16),

            // Customer Selection
            CustomerAutocomplete(
              onContactSelected: onContactSelected,
              // initialValue: selectedContact, // Removed unsupported parameter
            ),
            // Display contact error if any
            if (formErrors.containsKey('contact_id'))
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  formErrors['contact_id'] is List
                      ? formErrors['contact_id'].join(', ')
                      : formErrors['contact_id'].toString(),
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),

            const SizedBox(height: 16),

            // Quantity Input
            CustomizedInputField(
              controller: quantityController,
              labelText: 'الكمية',
              keyboardType: TextInputType.number,
              errorText: formErrors.containsKey('quantity')
                  ? (formErrors['quantity'] is List
                      ? formErrors['quantity'].join(', ')
                      : formErrors['quantity'].toString())
                  : null, // Pass quantity error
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

            const SizedBox(height: 16),

            // Price Input
            CustomizedInputField(
              controller: priceController,
              labelText: 'سعر الحجز',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              errorText: formErrors.containsKey('price')
                  ? (formErrors['price'] is List
                      ? formErrors['price'].join(', ')
                      : formErrors['price'].toString())
                  : null, // Pass price error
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
            Container(
              margin: const EdgeInsets.symmetric(vertical: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'إجمالي سعر الحجز:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${totalPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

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
                const SizedBox(height: 8),
                DateDropdowns(
                  title: '',
                  selectedDay: startDate?.day,
                  selectedMonth: startDate?.month,
                  selectedYear: startDate?.year,
                  onDayChanged: (day) {
                    // Initialize with current date if null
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
                    // Initialize with current date if null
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
                    // Initialize with current date if null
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
                // Display start date error if any
                if (formErrors.containsKey('reservation_start_date'))
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      formErrors['reservation_start_date'] is List
                          ? formErrors['reservation_start_date'].join(', ')
                          : formErrors['reservation_start_date'].toString(),
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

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
                const SizedBox(height: 8),
                DateDropdowns(
                  title: '',
                  selectedDay: endDate?.day,
                  selectedMonth: endDate?.month,
                  selectedYear: endDate?.year,
                  onDayChanged: (day) {
                    // Initialize with start date + 1 day if null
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
                    // Initialize with start date + 1 day if null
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
                    // Initialize with start date + 1 day if null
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
                // Display end date error if any
                if (formErrors.containsKey('reservation_end_date'))
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      formErrors['reservation_end_date'] is List
                          ? formErrors['reservation_end_date'].join(', ')
                          : formErrors['reservation_end_date'].toString(),
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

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
                  : null, // Pass notes error
            ),

            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton.icon(
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(isLoading
                  ? 'جاري الحفظ...'
                  : showPaymentOptions
                      ? 'متابعة للدفع'
                      : 'حفظ الحجز'),
              onPressed: isLoading ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
