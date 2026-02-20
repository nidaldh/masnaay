import 'package:flutter/material.dart';
import '../../models/contact_model.dart';
import '../../models/product/product_model.dart';
import '../../models/reservation/reservation.dart';
import '../../utils/date_formatter.dart';
import '../../utils/sizes.dart';
import '../../widgets/customized_input_field.dart';
import '../../widgets/common/customer_autocomplete.dart';
import '../../widgets/sales/product_autocomplete_field.dart';
import '../../widgets/sales/date_dropdowns.dart';
import '../../widgets/barcode_scanner_dialog.dart';

class DesktopReservationForm extends StatelessWidget {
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
  final List<Reservation> productReservations;
  final bool isLoadingReservations;
  final Function(ProductModel?) onProductSelected;
  final Function(ContactModel?) onContactSelected;
  final Function(String) onBarcodeDetected;
  final Function(DateTime?) onStartDateChanged;
  final Function(DateTime?) onEndDateChanged;
  final VoidCallback onSubmit;
  final bool showPaymentOptions;

  const DesktopReservationForm({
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
    this.productReservations = const [],
    this.isLoadingReservations = false,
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
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: SizedBox(
        width: 800, // Fixed width for desktop
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Sizes.paddingAll_24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Error Display
                if (error != null) ...[
                  Container(
                    padding: EdgeInsets.all(Sizes.paddingAll_16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: Sizes.width_12),
                        Expanded(
                          child: Text(
                            error!,
                            style: textTheme.bodyMedium
                                ?.copyWith(color: Colors.red.shade800),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Sizes.height_24),
                ],

                // Main Content Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Product & Quantity/Price
                    Expanded(
                      child: Card(
                        elevation: Sizes.elevation_2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('المنتج والكمية',
                                  style: textTheme.titleLarge),
                              SizedBox(height: Sizes.height_20),
                              // Product Selection
                              if (selectedProduct != null)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding:
                                          EdgeInsets.all(Sizes.paddingAll_12),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primaryContainer
                                            .withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(
                                            Sizes.radius_8),
                                        border: Border.all(
                                          color: colorScheme.primary
                                              .withOpacity(0.5),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.inventory_2,
                                                color: colorScheme.primary,
                                                size: Sizes.iconSize_24,
                                              ),
                                              SizedBox(width: Sizes.width_8),
                                              Expanded(
                                                child: Text(
                                                  selectedProduct!.name,
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: colorScheme.primary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: Sizes.height_8),
                                          Row(
                                            children: [
                                              Text(
                                                'رمز المنتج:',
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                              SizedBox(width: Sizes.width_4),
                                              Text(
                                                selectedProduct!.id,
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          ...[
                                            SizedBox(height: Sizes.height_4),
                                            Row(
                                              children: [
                                                Text(
                                                  'المخزون المتاح:',
                                                  style: textTheme.bodyMedium
                                                      ?.copyWith(
                                                    color: Colors.grey[700],
                                                  ),
                                                ),
                                                SizedBox(width: Sizes.width_4),
                                                Text(
                                                  '${selectedProduct!.quantity}',
                                                  style: textTheme.bodyMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: selectedProduct!
                                                                .quantity >
                                                            0
                                                        ? Colors.green[700]
                                                        : Colors.red[700],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (!isEditing)
                                      Padding(
                                        padding: EdgeInsets.only(
                                            top: Sizes.paddingAll_12),
                                        child: OutlinedButton.icon(
                                          icon: Icon(Icons.delete,
                                              color: Colors.red),
                                          label: Text('تغيير المنتج',
                                              style:
                                                  TextStyle(color: Colors.red)),
                                          onPressed: () {
                                            onProductSelected(null);
                                          },
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(color: Colors.red),
                                            padding: EdgeInsets.symmetric(
                                                horizontal: Sizes.horizontal_16,
                                                vertical: Sizes.vertical_12),
                                          ),
                                        ),
                                      ),
                                  ],
                                )
                              else
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: ProductAutocompleteField<
                                          ProductModel>(
                                        searchController:
                                            productSearchController,
                                        onSelected: (product) {
                                          onProductSelected(product);
                                        },
                                        displayStringForOption: (product) =>
                                            product.name,
                                        filterOption: (product, query) =>
                                            product.name.toLowerCase().contains(
                                                query.toLowerCase()) ||
                                            product.id
                                                .toString()
                                                .contains(query),
                                        selectedProduct: selectedProduct,
                                      ),
                                    ),
                                    SizedBox(width: Sizes.width_8),
                                    Padding(
                                      padding: EdgeInsets.only(
                                          top: Sizes.paddingTop_8),
                                      // Align with text field
                                      child: BarcodeScannerIconButton(
                                        onBarcodeDetected: onBarcodeDetected,
                                      ),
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
                                    style: const TextStyle(
                                        color: Colors.red, fontSize: 12),
                                  ),
                                ),
                              SizedBox(height: Sizes.height_20),
                              // Quantity Input
                              CustomizedInputField(
                                controller: quantityController,
                                labelText: 'الكمية المطلوبة',
                                keyboardType: TextInputType.number,
                                errorText: formErrors.containsKey('quantity')
                                    ? (formErrors['quantity'] is List
                                        ? formErrors['quantity'].join(', ')
                                        : formErrors['quantity'].toString())
                                    : null, // Pass quantity error
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'الرجاء إدخال الكمية';
                                  if (int.tryParse(value) == null ||
                                      int.parse(value) <= 0)
                                    return 'كمية غير صالحة';
                                  return null;
                                },
                              ),
                              SizedBox(height: Sizes.height_16),
                              // Price Input
                              CustomizedInputField(
                                controller: priceController,
                                labelText: 'سعر الحجز للقطعة',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                errorText: formErrors.containsKey('price')
                                    ? (formErrors['price'] is List
                                        ? formErrors['price'].join(', ')
                                        : formErrors['price'].toString())
                                    : null, // Pass price error
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'الرجاء إدخال السعر';
                                  if (double.tryParse(value) == null ||
                                      double.parse(value) < 0)
                                    return 'سعر غير صالح';
                                  return null;
                                },
                              ),
                              SizedBox(height: Sizes.height_20),
                              // Total Price Display
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: Sizes.horizontal_16,
                                    vertical: Sizes.vertical_12),
                                decoration: BoxDecoration(
                                  color: colorScheme.secondaryContainer
                                      .withOpacity(0.3),
                                  borderRadius:
                                      BorderRadius.circular(Sizes.radius_8),
                                  border: Border.all(
                                      color: colorScheme.secondary
                                          .withOpacity(0.5)),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('إجمالي سعر الحجز:',
                                        style: textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold)),
                                    Text(
                                      '${totalPrice.toStringAsFixed(2)}',
                                      style: textTheme.titleLarge?.copyWith(
                                        color: colorScheme.secondary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: Sizes.width_24),
                    // Right Column: Customer & Dates
                    Expanded(
                      child: Card(
                        elevation: Sizes.elevation_2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('العميل والتواريخ',
                                  style: textTheme.titleLarge),
                              SizedBox(height: Sizes.height_20),
                              // Customer Selection
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'اختيار العميل (مطلوب)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: selectedContact == null
                                          ? Colors.red
                                          : null,
                                    ),
                                  ),
                                  SizedBox(height: Sizes.height_8),
                                  CustomerAutocomplete(
                                    onContactSelected: onContactSelected,
                                  ),
                                  // Display contact error if any
                                  if (formErrors.containsKey('contact_id'))
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        formErrors['contact_id'] is List
                                            ? formErrors['contact_id']
                                                .join(', ')
                                            : formErrors['contact_id']
                                                .toString(),
                                        style: const TextStyle(
                                            color: Colors.red, fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                              SizedBox(height: Sizes.height_24),
                              // Dates
                              Text('تواريخ الحجز',
                                  style: textTheme.titleMedium),
                              SizedBox(height: Sizes.height_16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'تاريخ البداية (مطلوب)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          startDate == null ? Colors.red : null,
                                    ),
                                  ),
                                  SizedBox(height: Sizes.height_8),
                                  DateDropdowns(
                                    title: '',
                                    selectedDay: startDate?.day,
                                    selectedMonth: startDate?.month,
                                    selectedYear: startDate?.year,
                                    onDayChanged: (day) {
                                      // Initialize with current date if null
                                      if (startDate == null) {
                                        final now = DateTime.now();
                                        onStartDateChanged(DateTime(
                                            now.year, now.month, day ?? 1));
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
                                        onStartDateChanged(DateTime(
                                            now.year, month ?? 1, now.day));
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
                                        onStartDateChanged(DateTime(
                                            year ?? now.year,
                                            now.month,
                                            now.day));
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
                                  if (formErrors
                                      .containsKey('reservation_start_date'))
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        formErrors['reservation_start_date']
                                                is List
                                            ? formErrors[
                                                    'reservation_start_date']
                                                .join(', ')
                                            : formErrors[
                                                    'reservation_start_date']
                                                .toString(),
                                        style: const TextStyle(
                                            color: Colors.red, fontSize: 12),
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
                                      color:
                                          endDate == null ? Colors.red : null,
                                    ),
                                  ),
                                  SizedBox(height: Sizes.height_8),
                                  DateDropdowns(
                                    title: '',
                                    selectedDay: endDate?.day,
                                    selectedMonth: endDate?.month,
                                    selectedYear: endDate?.year,
                                    onDayChanged: (day) {
                                      // Initialize with start date + 1 day if null
                                      if (endDate == null) {
                                        final baseDate =
                                            startDate ?? DateTime.now();
                                        final suggestedEndDate = baseDate
                                            .add(const Duration(days: 1));
                                        onEndDateChanged(DateTime(
                                            suggestedEndDate.year,
                                            suggestedEndDate.month,
                                            day ?? suggestedEndDate.day));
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
                                        final baseDate =
                                            startDate ?? DateTime.now();
                                        final suggestedEndDate = baseDate
                                            .add(const Duration(days: 1));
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
                                        final baseDate =
                                            startDate ?? DateTime.now();
                                        final suggestedEndDate = baseDate
                                            .add(const Duration(days: 1));
                                        onEndDateChanged(DateTime(
                                            year ?? suggestedEndDate.year,
                                            suggestedEndDate.month,
                                            suggestedEndDate.day));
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
                                  if (formErrors
                                      .containsKey('reservation_end_date'))
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        formErrors['reservation_end_date']
                                                is List
                                            ? formErrors['reservation_end_date']
                                                .join(', ')
                                            : formErrors['reservation_end_date']
                                                .toString(),
                                        style: const TextStyle(
                                            color: Colors.red, fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Sizes.height_24),
                // Active Product Reservations Section
                if (selectedProduct != null) ...[
                  Card(
                    elevation: Sizes.elevation_2,
                    child: Padding(
                      padding: EdgeInsets.all(Sizes.paddingAll_20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.calendar_month,
                                  color: colorScheme.primary,
                                  size: Sizes.iconSize_24),
                              SizedBox(width: Sizes.width_8),
                              Text(
                                'الحجوزات النشطة للمنتج',
                                style: textTheme.titleLarge,
                              ),
                            ],
                          ),
                          SizedBox(height: Sizes.height_16),
                          if (isLoadingReservations)
                            Center(
                              child: Padding(
                                padding: EdgeInsets.all(Sizes.paddingAll_16),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (productReservations.isEmpty)
                            Container(
                              padding: EdgeInsets.all(Sizes.paddingAll_16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius:
                                    BorderRadius.circular(Sizes.radius_8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: const Center(
                                child: Text(
                                  'لا توجد حجوزات نشطة لهذا المنتج',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            )
                          else
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius:
                                    BorderRadius.circular(Sizes.radius_8),
                              ),
                              child: Column(
                                children: [
                                  // Header
                                  Container(
                                    decoration: BoxDecoration(
                                      color: colorScheme.primaryContainer
                                          .withOpacity(0.3),
                                      borderRadius: BorderRadius.only(
                                        topLeft:
                                            Radius.circular(Sizes.radius_8),
                                        topRight:
                                            Radius.circular(Sizes.radius_8),
                                      ),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: Sizes.horizontal_16,
                                        vertical: Sizes.vertical_12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            'العميل',
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.bold),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Text(
                                            'الكمية',
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.bold),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            'تاريخ البدء',
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.bold),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            'تاريخ الإنتهاء',
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.bold),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Text(
                                            'الحالة',
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.bold),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // List of Reservations
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: productReservations.length,
                                    separatorBuilder: (context, index) =>
                                        Divider(height: Sizes.height_2),
                                    itemBuilder: (context, index) {
                                      final reservation =
                                          productReservations[index];
                                      return Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: Sizes.horizontal_16,
                                            vertical: Sizes.vertical_12),
                                        color: index % 2 == 0
                                            ? Colors.white
                                            : Colors.grey.shade50,
                                        child: Row(
                                          children: [
                                            Expanded(
                                              flex: 3,
                                              child: Text(
                                                reservation.contactName,
                                                style: textTheme.bodyMedium,
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: Text(
                                                '${reservation.quantity}',
                                                style: textTheme.bodyMedium,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                dateFormatter.format(reservation
                                                    .reservationStartDate),
                                                style: textTheme.bodyMedium,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                dateFormatter.format(reservation
                                                    .reservationEndDate),
                                                style: textTheme.bodyMedium,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal:
                                                        Sizes.horizontal_8,
                                                    vertical: Sizes.vertical_5),
                                                decoration: BoxDecoration(
                                                  color: reservation.status
                                                      .getStatusColor(),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          Sizes.radius_12),
                                                ),
                                                child: Text(
                                                  reservation.status
                                                      .toDisplayString(),
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize:
                                                          Sizes.textSize_12),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          if (productReservations.isNotEmpty) ...[
                            SizedBox(height: Sizes.height_12),
                            Text(
                              '* هذه الحجوزات قد تتعارض مع حجزك الجديد. يرجى التحقق من التواريخ.',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.red.shade700,
                                fontSize: Sizes.textSize_12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: Sizes.height_24),
                ],
                // Notes Section
                Card(
                  elevation: Sizes.elevation_2,
                  child: Padding(
                    padding: EdgeInsets.all(Sizes.paddingAll_20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ملاحظات إضافية', style: textTheme.titleLarge),
                        SizedBox(height: Sizes.height_16),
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
                      ],
                    ),
                  ),
                ),
                SizedBox(height: Sizes.height_32),
                // Submit Button - Centered
                Center(
                  child: SizedBox(
                    width: 250, // Adjust width as needed
                    child: ElevatedButton.icon(
                      icon: isLoading
                          ? SizedBox(
                              width: Sizes.width_20,
                              height: Sizes.height_20,
                              child: CircularProgressIndicator(
                                  strokeWidth: Sizes.width_4,
                                  color: Colors.white),
                            )
                          : const Icon(Icons.save_alt_outlined), // Changed icon
                      label: Text(
                          isLoading
                              ? 'جاري الحفظ...'
                              : showPaymentOptions
                                  ? 'متابعة للدفع'
                                  : 'حفظ الحجز',
                          style: textTheme.labelLarge
                              ?.copyWith(color: Colors.white)),
                      onPressed: isLoading ? null : onSubmit,
                      style: ElevatedButton.styleFrom(
                        padding:
                            EdgeInsets.symmetric(vertical: Sizes.vertical_16),
                        backgroundColor: colorScheme.primary,
                        // Use primary color
                        foregroundColor: Colors.white,
                        // Ensure text/icon is white
                        textStyle: TextStyle(
                            fontSize: Sizes.textSize_16,
                            fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                        elevation: Sizes.elevation_3,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Sizes.height_16),
                // Add some padding at the bottom
              ],
            ),
          ),
        ),
      ),
    );
  }
}
