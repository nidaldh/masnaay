import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

/// A reusable product item card widget for mobile layouts.
///
/// This widget displays individual product information in a card format
/// with quantity, price, and total calculations.
class ProductItemCard extends StatelessWidget {
  /// The product to display
  final OrderProduct product;

  /// The color scheme to use (defaults to current theme)
  final ColorScheme? colorScheme;

  const ProductItemCard({
    super.key,
    required this.product,
    this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColorScheme = colorScheme ?? Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_8),
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: effectiveColorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_8,
                  vertical: Sizes.paddingAll_4,
                ),
                decoration: BoxDecoration(
                  color: effectiveColorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(Sizes.radius_4),
                ),
                child: Text(
                  '${product.quantity}x',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: effectiveColorScheme.onPrimaryContainer,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${'price'.tr()}: ${numberFormatter.format(product.price)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: effectiveColorScheme.onSurface.withAlpha(70),
                    ),
              ),
              Text(
                '${'total'.tr()}: ${numberFormatter.format(product.price * product.quantity)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: effectiveColorScheme.primary,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
