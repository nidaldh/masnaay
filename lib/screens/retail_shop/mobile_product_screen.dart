import 'package:flutter/material.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/screens/retail_shop/mobile_product_list.dart';

class MobileProductScreen extends StatelessWidget {
  final Function(BuildContext) buildFilters;

  const MobileProductScreen({
    super.key,
    required this.buildFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return Column(
          children: [
            // Product List
            Expanded(
              child: const MobileProductList(),
            ),
          ],
        );
      },
    );
  }
}
