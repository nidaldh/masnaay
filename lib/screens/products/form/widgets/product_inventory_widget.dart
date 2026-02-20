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
  final bool useCard;

  const ProductInventoryWidget({
    super.key,
    required this.countable,
    required this.onCountableChanged,
    required this.quantityController,
    required this.errors,
    this.isDesktop = false,
    required this.canViewQuantity,
    this.useCard = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final content = isDesktop
        ? _buildDesktopInventory(context, theme, colorScheme)
        : _buildMobileInventory(context, colorScheme);

    if (useCard) {
      return ProductFormCommon.buildCard(
        colorScheme: colorScheme,
        isDesktop: isDesktop,
        child: content,
      );
    }

    return content;
  }

  Widget _buildDesktopInventory(
      BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Column(
      children: [
        // Countable switch with enhanced styling
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(Sizes.radius_12),
          ),
          padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_14),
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
        if (countable && canViewQuantity) ...[
          Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: Sizes.paddingAll_10),
                  child: Text(
                    'availableQuantity'.tr(),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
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
      ],
    );
  }

  Widget _buildMobileInventory(BuildContext context, ColorScheme colorScheme) {
    return Column(
      children: [
        // Countable switch
        ProductFormCommon.buildSwitchListTile(
          context: context,
          title: 'countable'.tr(),
          subtitle: 'countableDescription'.tr(),
          value: countable,
          onChanged: onCountableChanged,
          colorScheme: colorScheme,
          icon: Icons.inventory_2,
          isDesktop: false,
        ),

        // Quantity field (only shown if countable and can view quantity)
        if (countable && canViewQuantity) ...[
          SizedBox(height: Sizes.height_8),
          CustomizedInputField(
            labelText: 'availableQuantity'.tr(),
            keyboardType: TextInputType.number,
            controller: quantityController,
            errorText: errors['quantity'],
          ),
        ],
      ],
    );
  }
}
