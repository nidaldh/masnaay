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
import 'package:mahaly/models/product/product_model.dart';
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
  final bool canViewPrice;
  final bool canViewCost;
  final bool canViewQuantity;
  final String? selectedGroup;
  final Function(String?) onGroupChanged;
  final dynamic currentProductId;
  final bool isParent;
  final Function(bool) onIsParentChanged;
  final List<ProductModel> parentProducts;
  final String? selectedParentId;
  final Function(String?) onParentChanged;
  final bool enableVariations;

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
    required this.canViewPrice,
    required this.canViewCost,
    required this.canViewQuantity,
    this.selectedGroup,
    required this.onGroupChanged,
    this.currentProductId,
    this.isParent = false,
    required this.onIsParentChanged,
    this.parentProducts = const [],
    this.selectedParentId,
    required this.onParentChanged,
    this.enableVariations = false,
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
              // Right column - Essential Info (Name, Pricing)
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
                      isParent: isParent,
                      onIsParentChanged: onIsParentChanged,
                      parentProducts: parentProducts,
                      selectedParentId: selectedParentId,
                      onParentChanged: onParentChanged,
                      enableVariations: enableVariations,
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
                  ],
                ),
              ),

              SizedBox(width: Sizes.paddingAll_25),

              // Left column - Management (Inventory, Barcodes, Attributes)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductFormCommon.buildCard(
                      colorScheme: colorScheme,
                      isDesktop: true,
                      padding: EdgeInsets.zero,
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
                            useCard: false,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: Sizes.paddingAll_20),
                            child: Divider(
                              height: 5,
                              thickness: 1,
                              color: colorScheme.outlineVariant,
                            ),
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
                            isDesktop: true,
                          ),
                        ],
                      ),
                    ),
                    if (showAttributes && attributes.isNotEmpty) ...[
                      SizedBox(height: Sizes.paddingAll_20),
                      ProductAttributesWidget(
                        attributes: attributes,
                        formValues: formValues,
                        errors: errors,
                        optionsService: optionsService,
                        setState: setState,
                        isDesktop: true,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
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

  Widget _buildSubmitButton(ColorScheme colorScheme) {
    if (onSubmitAndAddNew == null) {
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
