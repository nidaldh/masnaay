import 'package:flutter/material.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/widgets/product_filter_search_form.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/screens/retail_shop/mobile_product_list.dart';

class MobileProductWidget extends StatelessWidget {
  const MobileProductWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return Column(
          children: [
            ProductFilterSearchForm(),
            Expanded(
              child: const MobileProductList(),
            ),
          ],
        );
      },
    );
  }
}
