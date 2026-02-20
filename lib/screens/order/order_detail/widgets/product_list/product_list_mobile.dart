import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/decorated_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/product_list/product_item_card.dart';

/// Mobile-specific product list widget.
///
/// This widget displays products in a mobile-friendly card layout
/// with individual product cards stacked vertically.
class ProductListMobile extends StatelessWidget {
  /// The list of products to display
  final List<OrderProduct> products;

  /// The color scheme to use (defaults to current theme)
  final ColorScheme? colorScheme;

  /// Custom padding for the card
  final EdgeInsetsGeometry? padding;

  const ProductListMobile({
    super.key,
    required this.products,
    this.colorScheme,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColorScheme = colorScheme ?? Theme.of(context).colorScheme;
    final effectivePadding = padding ?? EdgeInsets.all(Sizes.paddingAll_16);

    return DecoratedCard(
      padding: effectivePadding,
      children: [
        Row(
          children: [
            Icon(Icons.shopping_bag_outlined,
                color: effectiveColorScheme.primary),
            SizedBox(width: Sizes.width_8),
            Text(
              'orderProductsCount'.tr(args: [products.length.toString()]),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: effectiveColorScheme.primary,
                  ),
            ),
          ],
        ),
        Divider(height: Sizes.height_20),
        if (products.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_20),
              child: Column(
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: Sizes.iconSize_50,
                    color: effectiveColorScheme.onSurface.withAlpha(50),
                  ),
                  SizedBox(height: Sizes.height_8),
                  Text(
                    'noProducts'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: effectiveColorScheme.onSurface.withAlpha(70),
                        ),
                  ),
                ],
              ),
            ),
          )
        else
          ...products.map((product) => ProductItemCard(
                product: product,
                colorScheme: effectiveColorScheme,
              )),
      ],
    );
  }
}
