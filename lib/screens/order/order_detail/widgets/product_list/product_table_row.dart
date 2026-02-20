import 'package:flutter/material.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

/// A reusable product table row widget for desktop layouts.
///
/// This widget displays individual product information in a table row format
/// with quantity badge, name, price, quantity, and total columns.
class ProductTableRow extends StatelessWidget {
  /// The product to display
  final OrderProduct product;

  /// Whether this row has even index (for alternating colors)
  final bool isEven;

  /// The color scheme to use (defaults to current theme)
  final ColorScheme? colorScheme;

  const ProductTableRow({
    super.key,
    required this.product,
    required this.isEven,
    this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColorScheme = colorScheme ?? Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: isEven
            ? effectiveColorScheme.surfaceContainerLowest
            : Colors.transparent,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_12,
        horizontal: Sizes.paddingAll_10,
      ),
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_5),
      child: Row(
        children: [
          Container(
            width: Sizes.width_35,
            height: Sizes.height_35,
            decoration: BoxDecoration(
              color: effectiveColorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Center(
              child: Text(
                '${product.quantity}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: effectiveColorScheme.onPrimaryContainer,
                    ),
              ),
            ),
          ),
          SizedBox(width: Sizes.width_15),
          Expanded(
            flex: 3,
            child: Text(
              product.name,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              numberFormatter.format(product.price),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: effectiveColorScheme.primary,
                  ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              product.quantity.toString(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              numberFormatter.format(product.price * product.quantity),
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
