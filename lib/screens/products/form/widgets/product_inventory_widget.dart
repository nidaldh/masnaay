import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/screens/products/form/widgets/product_form_common.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductInventoryWidget extends StatelessWidget {
  final bool countable;
  final Function(bool) onCountableChanged;
  final TextEditingController quantityController;
  final Map<String, dynamic> errors;
  final bool isDesktop;
  final bool canViewQuantity;

  const ProductInventoryWidget({
    super.key,
    required this.countable,
    required this.onCountableChanged,
    required this.quantityController,
    required this.errors,
    this.isDesktop = false,
    required this.canViewQuantity,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (isDesktop) {
      return _buildDesktopInventory(context, theme, colorScheme);
    } else {
      return _buildMobileInventory(context, colorScheme);
    }
  }

  Widget _buildDesktopInventory(
      BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return ProductFormCommon.buildCard(
      colorScheme: colorScheme,
      isDesktop: true,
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
            child: ProductFormCommon.buildSwitchListTile(
              context: context,
              title: 'countable'.tr(),
              subtitle: 'countableDescription'.tr(),
              value: countable,
              onChanged: onCountableChanged,
              colorScheme: colorScheme,
              icon: Icons.inventory_2,
              isDesktop: true,
            ),
          ),

          // Animated inventory quantity field
          if (countable && canViewQuantity)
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
                      'availableQuantity'.tr(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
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

  Widget _buildMobileInventory(BuildContext context, ColorScheme colorScheme) {
    return Column(
      children: [
        // Countable switch
        ProductFormCommon.buildCard(
          colorScheme: colorScheme,
          isDesktop: false,
          child: ProductFormCommon.buildSwitchListTile(
            context: context,
            title: 'countable'.tr(),
            subtitle: 'countableDescription'.tr(),
            value: countable,
            onChanged: onCountableChanged,
            colorScheme: colorScheme,
            icon: Icons.inventory_2,
            isDesktop: false,
          ),
        ),

        // Quantity field (only shown if countable and can view quantity)
        if (countable && canViewQuantity)
          ProductFormCommon.buildCard(
            colorScheme: colorScheme,
            isDesktop: false,
            child: Column(
              children: [
                CustomizedInputField(
                  labelText: 'availableQuantity'.tr(),
                  keyboardType: TextInputType.number,
                  controller: quantityController,
                  errorText: errors['quantity'],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
