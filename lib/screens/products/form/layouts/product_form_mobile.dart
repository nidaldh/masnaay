import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/screens/products/product_barcode_section.dart';
import 'package:mahaly/screens/products/form/widgets/product_form_common.dart';
import 'package:mahaly/screens/products/form/widgets/product_basic_info_widget.dart';
import 'package:mahaly/screens/products/form/widgets/product_pricing_widget.dart';
import 'package:mahaly/screens/products/form/widgets/product_inventory_widget.dart';
import 'package:mahaly/screens/products/form/widgets/product_attributes_widget.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/sizes.dart';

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
  final bool canViewPrice;
  final bool canViewCost;
  final bool canViewQuantity;
  final String? selectedGroup;
  final Function(String?) onGroupChanged;
  final dynamic currentProductId;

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
    required this.canViewPrice,
    required this.canViewCost,
    required this.canViewQuantity,
    this.selectedGroup,
    required this.onGroupChanged,
    this.currentProductId,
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
          ProductBasicInfoWidget(
            nameController: nameController,
            errors: errors,
            setState: setState,
            isDesktop: false,
            selectedGroup: selectedGroup,
            onGroupChanged: onGroupChanged,
          ),
          ProductPricingWidget(
            salePriceController: salePriceController,
            costPriceController: costPriceController,
            reservationPriceController: reservationPriceController,
            errors: errors,
            setState: setState,
            isDesktop: false,
            canViewPrice: canViewPrice,
            canViewCost: canViewCost,
          ),
          ProductInventoryWidget(
            countable: countable,
            onCountableChanged: onCountableChanged,
            quantityController: quantityController,
            errors: errors,
            isDesktop: false,
            canViewQuantity: canViewQuantity,
          ),
          ProductBarcodeSection(
            initialBarcodes: barcodes,
            initialEnabled: enableBarcodes,
            onEnabledChanged: onBarcodesEnabledChanged,
            onBarcodesChanged: onBarcodesChanged,
            error: errors['barcodes'],
            currentProductId: currentProductId,
            productName: nameController.text,
            price: double.tryParse(salePriceController.text),
          ),
          if (showAttributes && attributes.isNotEmpty)
            ProductAttributesWidget(
              attributes: attributes,
              formValues: formValues,
              errors: errors,
              optionsService: optionsService,
              setState: setState,
              isDesktop: false,
            ),
          _buildSubmitButton(context, colorScheme),
        ],
      ),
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
}
