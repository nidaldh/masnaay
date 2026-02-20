import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/screens/products/product_barcode_section.dart';
import 'package:mahaly/screens/products/form/widgets/product_form_common.dart';
import 'package:mahaly/screens/products/form/widgets/product_basic_info_widget.dart';
import 'package:mahaly/screens/products/form/widgets/product_pricing_widget.dart';
import 'package:mahaly/screens/products/form/widgets/product_inventory_widget.dart';
import 'package:mahaly/screens/products/form/widgets/product_attributes_widget.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductFormDesktopLayout extends StatelessWidget {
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
  final Widget? actionsDropDown;
  final bool canViewPrice;
  final bool canViewCost;
  final bool canViewQuantity;
  final String? selectedGroup;
  final Function(String?) onGroupChanged;
  final dynamic currentProductId;

  const ProductFormDesktopLayout({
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
    this.actionsDropDown,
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
      padding: EdgeInsets.all(Sizes.paddingAll_25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with title and save button
          _buildHeader(context, colorScheme),

          SizedBox(height: Sizes.height_24),

          // Main content area with two columns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column - Basic info and pricing
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductBasicInfoWidget(
                      nameController: nameController,
                      errors: errors,
                      setState: setState,
                      isDesktop: true,
                      selectedGroup: selectedGroup,
                      onGroupChanged: onGroupChanged,
                    ),
                    SizedBox(height: Sizes.paddingAll_20),
                    ProductPricingWidget(
                      salePriceController: salePriceController,
                      costPriceController: costPriceController,
                      reservationPriceController: reservationPriceController,
                      errors: errors,
                      setState: setState,
                      isDesktop: true,
                      canViewPrice: canViewPrice,
                      canViewCost: canViewCost,
                    ),
                    if (showAttributes && attributes.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: Sizes.paddingAll_20),
                        child: ProductAttributesWidget(
                          attributes: attributes,
                          formValues: formValues,
                          errors: errors,
                          optionsService: optionsService,
                          setState: setState,
                          isDesktop: true,
                        ),
                      ),
                  ],
                ),
              ),

              SizedBox(width: Sizes.paddingAll_25),

              // Right column - Inventory and barcodes
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductInventoryWidget(
                      countable: countable,
                      onCountableChanged: onCountableChanged,
                      quantityController: quantityController,
                      errors: errors,
                      isDesktop: true,
                      canViewQuantity: canViewQuantity,
                    ),
                    SizedBox(height: Sizes.paddingAll_20),
                    _buildBarcodeSection(theme, colorScheme),
                  ],
                ),
              ),
            ],
          ),

          // Submit button for mobile view (hidden on desktop)
          !ResponsiveUtils.isDesktopOrTabletScreen(context)
              ? Padding(
                  padding: EdgeInsets.only(top: Sizes.paddingAll_30),
                  child: _buildSubmitButton(colorScheme),
                )
              : const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: Sizes.iconSize_30,
              color: colorScheme.primary,
            ),
            SizedBox(width: Sizes.width_10),
            Text(
              'productInfo'.tr(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
            ),
          ],
        ),
        ResponsiveUtils.isDesktopOrTabletScreen(context)
            ? SizedBox(
                // width: Sizes.width_200,
                child: _buildSubmitButton(colorScheme),
              )
            : const SizedBox.shrink(),
      ],
    );
  }

  Widget _buildBarcodeSection(ThemeData theme, ColorScheme colorScheme) {
    return ProductFormCommon.buildCard(
      colorScheme: colorScheme,
      isDesktop: true,
      padding: EdgeInsets.only(bottom: Sizes.paddingAll_10),
      child: ProductBarcodeSection(
        initialBarcodes: barcodes,
        initialEnabled: enableBarcodes,
        onEnabledChanged: onBarcodesEnabledChanged,
        onBarcodesChanged: onBarcodesChanged,
        error: errors['barcodes'],
        currentProductId: currentProductId,
        productName: nameController.text,
        price: double.tryParse(salePriceController.text),
      ),
    );
  }

  Widget _buildSubmitButton(ColorScheme colorScheme) {
    // If we have actions dropdown, it means we're editing an existing product
    // In that case, only show the regular save button
    if (actionsDropDown != null || onSubmitAndAddNew == null) {
      return ProductFormCommon.buildEditProductSubmitButton(
        isSubmitting: isSubmitting,
        onSave: onSubmit,
        colorScheme: colorScheme,
        isDesktop: true,
      );
    }

    // For new products, show both buttons
    return ProductFormCommon.buildNewProductSubmitButtons(
      isSubmitting: isSubmitting,
      onSave: onSubmit,
      onSaveAndAddNew: onSubmitAndAddNew,
      colorScheme: colorScheme,
      isDesktop: true,
    );
  }
}
