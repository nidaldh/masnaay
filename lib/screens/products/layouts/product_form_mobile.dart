import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/screens/products/product_barcode_section.dart';
import 'package:mahaly/screens/products/layouts/product_form_common.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/form_field_builder.dart';
import 'package:easy_localization/easy_localization.dart';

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
  final Function()? onSubmitAndAddNew;
  final Function(Function) setState;
  final bool isSubmitting;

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
    this.onSubmitAndAddNew,
    required this.setState,
    required this.isSubmitting,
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
          _buildSectionHeader(context, 'basic_information'.tr()),
          CustomizedInputField(
            labelText: 'product_name'.tr(),
            controller: nameController,
            errorText: errors['name'],
            validator: (value) => _validateText(value, 'يرجى إدخال اسم المنتج'),
          ),
          _buildSectionHeader(context, 'pricing'.tr()),
          _buildPriceFields(context, colorScheme),
          _buildCountableSwitch(context, theme),
          if (countable) _buildInventoryFields(context),
          ProductBarcodeSection(
            initialBarcodes: barcodes,
            initialEnabled: enableBarcodes,
            onEnabledChanged: onBarcodesEnabledChanged,
            onBarcodesChanged: onBarcodesChanged,
            error: errors['barcodes'],
          ),
          if (showAttributes && attributes.isNotEmpty)
            _buildAttributesSection(context),
          _buildSubmitButton(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return ProductFormCommon.buildSectionHeader(
      context: context,
      title: title,
      colorScheme: Theme.of(context).colorScheme,
      isDesktop: false,
    );
  }

  Widget _buildPriceFields(BuildContext context, ColorScheme colorScheme) {
    final store = UserManager.store;
    final showReservationField = store?.enableReservation == true;

    return ProductFormCommon.buildCard(
      colorScheme: colorScheme,
      isDesktop: false,
      child: Column(
        children: [
          CustomizedInputField(
            labelText: 'sale_price'.tr(),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            controller: salePriceController,
            errorText: errors['salePrice'],
          ),
          SizedBox(height: Sizes.paddingAll_12),
          CustomizedInputField(
            labelText: 'cost_price'.tr(),
            errorText: errors['costPrice'],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            controller: costPriceController,
          ),
          if (showReservationField) ...[
            SizedBox(height: Sizes.paddingAll_12),
            CustomizedInputField(
              labelText: 'reservation_price'.tr(),
              errorText: errors['reservationPrice'],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              controller: reservationPriceController,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCountableSwitch(BuildContext context, ThemeData theme) {
    return ProductFormCommon.buildCard(
      colorScheme: theme.colorScheme,
      isDesktop: false,
      child: ProductFormCommon.buildSwitchListTile(
        context: context,
        title: 'countable'.tr(),
        subtitle: 'countable_description'.tr(),
        value: countable,
        onChanged: onCountableChanged,
        colorScheme: theme.colorScheme,
        icon: Icons.inventory_2,
        isDesktop: false,
      ),
    );
  }

  Widget _buildInventoryFields(BuildContext context) {
    return ProductFormCommon.buildCard(
      colorScheme: Theme.of(context).colorScheme,
      isDesktop: false,
      child: Column(
        children: [
          CustomizedInputField(
            labelText: 'available_quantity'.tr(),
            keyboardType: TextInputType.number,
            controller: quantityController,
            errorText: errors['quantity'],
          ),
        ],
      ),
    );
  }

  Widget _buildAttributesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader(context, 'additional_attributes'.tr()),
        ProductFormCommon.buildCard(
          colorScheme: Theme.of(context).colorScheme,
          isDesktop: false,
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

  Widget _buildSubmitButton(BuildContext context, ColorScheme colorScheme) {
    // If onSubmitAndAddNew is null, only show the regular save button
    if (onSubmitAndAddNew == null) {
      return Padding(
        padding: EdgeInsets.only(top: Sizes.paddingAll_20),
        child: ProductFormCommon.buildEditProductSubmitButton(
          isSubmitting: isSubmitting,
          onSave: onSubmit,
          colorScheme: colorScheme,
          isDesktop: false,
        ),
      );
    }

    // For new products, show both buttons
    return Padding(
      padding: EdgeInsets.only(top: Sizes.paddingAll_20),
      child: ProductFormCommon.buildNewProductSubmitButtons(
        isSubmitting: isSubmitting,
        onSave: onSubmit,
        onSaveAndAddNew: onSubmitAndAddNew,
        colorScheme: colorScheme,
        isDesktop: false,
      ),
    );
  }

  String? _validateText(String? value, String errorMessage) {
    return (value == null || value.isEmpty) ? errorMessage : null;
  }
}
