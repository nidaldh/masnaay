import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/screens/products/product_barcode_section.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/form_field_builder.dart';

class ProductFormMobileLayout extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController salePriceController;
  final TextEditingController costPriceController;
  final TextEditingController quantityController;
  final TextEditingController? reservationPriceController;
  final bool countable;
  final Function(bool) onCountableChanged;
  final bool enableBarcodes;
  final List<String> barcodes;
  final Function(bool) onBarcodesEnabledChanged;
  final Function(List<String>) onBarcodesChanged;
  final Map<String, dynamic> formValues;
  final Map<String, dynamic> errors;
  final List<ProductAttribute> attributes;
  final OptionsService optionsService;
  final bool showAttributes;
  final Function() onSubmit;
  final Function(Function) setState;

  const ProductFormMobileLayout({
    super.key,
    required this.nameController,
    required this.salePriceController,
    required this.costPriceController,
    required this.quantityController,
    this.reservationPriceController,
    required this.countable,
    required this.onCountableChanged,
    required this.enableBarcodes,
    required this.barcodes,
    required this.onBarcodesEnabledChanged,
    required this.onBarcodesChanged,
    required this.formValues,
    required this.errors,
    required this.attributes,
    required this.optionsService,
    required this.showAttributes,
    required this.onSubmit,
    required this.setState,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader('المعلومات الأساسية'),
          CustomizedInputField(
            labelText: 'اسم المنتج',
            controller: nameController,
            errorText: errors['name'],
            validator: (value) => _validateText(value, 'يرجى إدخال اسم المنتج'),
          ),
          _buildSectionHeader('التسعير'),
          _buildPriceFields(colorScheme),
          _buildCountableSwitch(theme),
          if (countable) _buildInventoryFields(),
          ProductBarcodeSection(
            initialBarcodes: barcodes,
            initialEnabled: enableBarcodes,
            onEnabledChanged: onBarcodesEnabledChanged,
            onBarcodesChanged: onBarcodesChanged,
            error: errors['barcodes'],
          ),
          if (showAttributes && attributes.isNotEmpty)
            _buildAttributesSection(),
          _buildSubmitButton(colorScheme),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: Sizes.textSize_18,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
    );
  }

  Widget _buildPriceFields(ColorScheme colorScheme) {
    final store = UserManager.store;
    final showReservationField = store?.enableReservation == true;

    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          children: [
            CustomizedInputField(
              labelText: 'سعر البيع',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              controller: salePriceController,
              errorText: errors['salePrice'],
            ),
            SizedBox(height: Sizes.paddingAll_12),
            CustomizedInputField(
              labelText: 'سعر التكلفة',
              errorText: errors['costPrice'],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              controller: costPriceController,
            ),
            if (showReservationField) ...[
              SizedBox(height: Sizes.paddingAll_12),
              CustomizedInputField(
                labelText: 'سعر الحجز',
                errorText: errors['reservationPrice'],
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                controller: reservationPriceController,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCountableSwitch(ThemeData theme) {
    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: SwitchListTile(
        title: const Text(
          'قابل للعد',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: const Text('تفعيل لإدارة المخزون'),
        value: countable,
        activeColor: theme.primaryColor,
        inactiveTrackColor: Colors.grey[300],
        contentPadding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
        onChanged: onCountableChanged,
      ),
    );
  }

  Widget _buildInventoryFields() {
    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          children: [
            CustomizedInputField(
              labelText: 'الكمية المتاحة',
              keyboardType: TextInputType.number,
              controller: quantityController,
              errorText: errors['quantity'],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader('الخصائص الإضافية'),
        Card(
          elevation: Sizes.elevation_1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: attributes.length,
              separatorBuilder: (_, __) => Divider(height: Sizes.paddingAll_20),
              itemBuilder: (context, index) {
                return _buildFormField(context, attributes[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormField(BuildContext context, ProductAttribute attribute) {
    return buildFormField(
      context,
      attribute,
      formValues,
      errors,
      setState,
      optionsService,
    );
  }

  Widget _buildSubmitButton(ColorScheme colorScheme) {
    return Padding(
      padding: EdgeInsets.only(top: Sizes.paddingAll_20),
      child: ElevatedButton.icon(
        icon: Icon(Icons.save_outlined, size: Sizes.iconSize_20),
        label: const Text('حفظ المنتج'),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_16,
            horizontal: Sizes.paddingAll_20,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
        ),
        onPressed: onSubmit,
      ),
    );
  }

  String? _validateText(String? value, String errorMessage) {
    return (value == null || value.isEmpty) ? errorMessage : null;
  }
}
