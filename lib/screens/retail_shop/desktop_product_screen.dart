import 'package:flutter/material.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/retail_shop/desktop_product_table.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';

class DesktopProductScreen extends StatelessWidget {
  final Function(BuildContext) buildFilters;

  const DesktopProductScreen({
    super.key,
    required this.buildFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filters Section
            Container(
              width: Sizes.width_300,
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Card(
                elevation: Sizes.elevation_1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                ),
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_16),
                  child: buildFilters(context),
                ),
              ),
            ),

            // Main Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: DesktopProductTable(),
              ),
            ),
          ],
        );
      },
    );
  }
}
