import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/decorated_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/product_list/product_table_row.dart';

/// Desktop-specific product list widget.
///
/// This widget displays products in a desktop-friendly table layout
/// with column headers and alternating row colors.
class ProductListDesktop extends StatelessWidget {
  /// The list of products to display
  final List<OrderProduct> products;

  /// The color scheme to use (defaults to current theme)
  final ColorScheme? colorScheme;

  /// Custom padding for the card
  final EdgeInsetsGeometry? padding;

  const ProductListDesktop({
    super.key,
    required this.products,
    this.colorScheme,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColorScheme = colorScheme ?? Theme.of(context).colorScheme;
    final effectivePadding = padding ?? EdgeInsets.all(Sizes.paddingAll_24);

    return DecoratedCard(
      padding: effectivePadding,
      children: [
        Row(
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              color: effectiveColorScheme.primary,
              size: Sizes.iconSize_24,
            ),
            SizedBox(width: Sizes.width_12),
            Text(
              'orderProductsCount'.tr(args: [products.length.toString()]),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: effectiveColorScheme.primary,
                  ),
            ),
          ],
        ),
        Divider(height: Sizes.height_30),
        // Enhanced product list with column headers
        Row(
          children: [
            SizedBox(width: Sizes.width_50),
            Expanded(
              flex: 3,
              child: Text(
                'productNameHeader'.tr(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: effectiveColorScheme.onSurface.withAlpha(70),
                    ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                'price'.tr(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: effectiveColorScheme.onSurface.withAlpha(70),
                    ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                'quantity'.tr(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: effectiveColorScheme.onSurface.withAlpha(70),
                    ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                'total'.tr(),
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: effectiveColorScheme.onSurface.withAlpha(70),
                    ),
              ),
            ),
          ],
        ),
        SizedBox(height: Sizes.height_10),
        // Product list with elegant hover effects
        ...products.asMap().entries.map((entry) {
          final int index = entry.key;
          final OrderProduct product = entry.value;

          return ProductTableRow(
            product: product,
            isEven: index % 2 == 0,
            colorScheme: effectiveColorScheme,
          );
        }),
      ],
    );
  }
}
