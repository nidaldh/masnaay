import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/screens/products/product_barcode_section.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/form_field_builder.dart';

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
  final Function(Function) setState;
  final Widget? actionsDropDown;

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
    required this.setState,
    this.actionsDropDown,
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
                    _buildBasicInfoCard(theme, colorScheme),
                    SizedBox(height: Sizes.paddingAll_20),
                    _buildPricingCard(theme, colorScheme),
                    if (showAttributes && attributes.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: Sizes.paddingAll_20),
                        child: _buildAttributesCard(theme, colorScheme),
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
                    _buildInventorySection(theme, colorScheme),
                    SizedBox(height: Sizes.paddingAll_20),
                    _buildBarcodeSection(theme, colorScheme),
                  ],
                ),
              ),
            ],
          ),

          // Submit button for mobile view (hidden on desktop)
          MediaQuery.of(context).size.width < 1200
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
              'معلومات المنتج',
              style: TextStyle(
                fontSize: Sizes.textSize_24,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        MediaQuery.of(context).size.width >= 1200
            ? SizedBox(
                width: Sizes.width_200,
                child: _buildSubmitButton(colorScheme),
              )
            : const SizedBox.shrink(),
      ],
    );
  }

  Widget _buildBasicInfoCard(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: Sizes.elevation_1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.2)),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              'المعلومات الأساسية',
              colorScheme,
              icon: Icons.info_outline,
            ),
            SizedBox(height: Sizes.height_8),
            CustomizedInputField(
              labelText: 'اسم المنتج',
              controller: nameController,
              errorText: errors['name'],
              validator: (value) =>
                  _validateText(value, 'يرجى إدخال اسم المنتج'),
              hintText: 'أدخل اسم المنتج',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingCard(ThemeData theme, ColorScheme colorScheme) {
    final store = UserManager.store;
    final showReservationField = store?.enableReservation == true;

    return Card(
      elevation: Sizes.elevation_1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.2)),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              'التسعير',
              colorScheme,
              icon: Icons.attach_money,
            ),
            SizedBox(height: Sizes.height_16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomizedInputField(
                    labelText: 'سعر البيع',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    controller: salePriceController,
                    errorText: errors['salePrice'],
                    hintText: '0.00',
                    onChanged: (value) => setState(() {}),
                  ),
                ),
                SizedBox(width: Sizes.width_16),
                Expanded(
                  child: CustomizedInputField(
                    labelText: 'سعر التكلفة',
                    errorText: errors['costPrice'],
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    controller: costPriceController,
                    hintText: '0.00',
                    onChanged: (value) => setState(() {}),
                  ),
                ),
              ],
            ),
            if (showReservationField) ...[
              SizedBox(height: Sizes.height_16),
              CustomizedInputField(
                labelText: 'سعر الحجز',
                errorText: errors['reservationPrice'],
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                controller: reservationPriceController,
                hintText: '0.00',
                onChanged: (value) => setState(() {}),
              ),
            ],
            SizedBox(height: Sizes.height_10),
            _buildProfitMarginIndicator(theme, colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildProfitMarginIndicator(ThemeData theme, ColorScheme colorScheme) {
    final salePrice = double.tryParse(salePriceController.text) ?? 0;
    final costPrice = double.tryParse(costPriceController.text) ?? 0;

    if (salePrice <= 0 || costPrice <= 0) {
      return const SizedBox.shrink();
    }

    final profit = salePrice - costPrice;
    final margin = costPrice > 0 ? (profit / salePrice) * 100 : 0;
    Color marginColor = Colors.green.shade400;
    if (margin < 10) {
      marginColor = Colors.red.shade400;
    } else if (margin < 20) {
      marginColor = Colors.orange.shade400;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.only(top: Sizes.paddingAll_10),
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_12,
        vertical: Sizes.paddingAll_8,
      ),
      decoration: BoxDecoration(
        color: marginColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: marginColor.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            margin < 10 ? Icons.warning : Icons.check_circle,
            size: Sizes.iconSize_16,
            color: marginColor,
          ),
          SizedBox(width: Sizes.width_8),
          Text(
            'هامش الربح: ${margin.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: FontWeight.w500,
              color: marginColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventorySection(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: Sizes.elevation_1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // Countable switch with enhanced styling
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Sizes.radius_12),
                topRight: Radius.circular(Sizes.radius_12),
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
            child: SwitchListTile(
              title: Row(
                children: [
                  Icon(
                    Icons.inventory_2,
                    size: Sizes.iconSize_20,
                    color: countable ? colorScheme.primary : Colors.grey,
                  ),
                  SizedBox(width: Sizes.width_10),
                  Text(
                    'قابل للعد',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: countable
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              subtitle: Text(
                'تفعيل لإدارة المخزون',
                style: TextStyle(
                  fontSize: Sizes.textSize_12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              value: countable,
              activeColor: colorScheme.primary,
              inactiveThumbColor: Colors.grey,
              inactiveTrackColor: Colors.grey[300],
              onChanged: onCountableChanged,
            ),
          ),

          // Animated inventory quantity field
          if (countable)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(Sizes.radius_12),
                  bottomRight: Radius.circular(Sizes.radius_12),
                ),
              ),
              padding: EdgeInsets.all(Sizes.paddingAll_20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: Sizes.paddingAll_10),
                    child: Text(
                      'الكمية المتاحة',
                      style: TextStyle(
                        fontSize: Sizes.textSize_16,
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  CustomizedInputField(
                    keyboardType: TextInputType.number,
                    controller: quantityController,
                    errorText: errors['quantity'],
                    hintText: '0',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBarcodeSection(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: Sizes.elevation_1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.2)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: Sizes.paddingAll_10),
        child: ProductBarcodeSection(
          initialBarcodes: barcodes,
          initialEnabled: enableBarcodes,
          onEnabledChanged: onBarcodesEnabledChanged,
          onBarcodesChanged: onBarcodesChanged,
          error: errors['barcodes'],
        ),
      ),
    );
  }

  Widget _buildAttributesCard(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.2)),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              'الخصائص الإضافية',
              colorScheme,
              icon: Icons.category,
            ),
            SizedBox(height: Sizes.height_16),
            _buildAttributesList(colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributesList(ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.3)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: attributes.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          thickness: 1,
          indent: Sizes.paddingAll_16,
          endIndent: Sizes.paddingAll_16,
          color: colorScheme.outlineVariant.withOpacity(0.2),
        ),
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_16,
              vertical: Sizes.paddingAll_10,
            ),
            child: _buildFormField(context, attributes[index]),
          );
        },
      ),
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

  Widget _buildSectionHeader(String title, ColorScheme colorScheme,
      {IconData? icon}) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: Sizes.iconSize_22,
            color: colorScheme.primary,
          ),
          SizedBox(width: Sizes.width_8),
        ],
        Text(
          title,
          style: TextStyle(
            fontSize: Sizes.textSize_18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(ColorScheme colorScheme) {
    return ElevatedButton.icon(
      icon: Icon(
        Icons.save_outlined,
        size: Sizes.iconSize_22,
      ),
      label: const Text('حفظ المنتج'),
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: Sizes.elevation_2,
        padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_16,
          horizontal: Sizes.paddingAll_20,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
      ),
      onPressed: onSubmit,
    );
  }

  String? _validateText(String? value, String errorMessage) {
    return (value == null || value.isEmpty) ? errorMessage : null;
  }
}
