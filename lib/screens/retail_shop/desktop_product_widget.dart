import 'package:flutter/material.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/retail_shop/desktop_product_table.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/product_filter_search_form.dart';
import 'package:provider/provider.dart';

class DesktopProductWidget extends StatelessWidget {
  const DesktopProductWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: Card(
                elevation: Sizes.elevation_1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                ),
                child: ProductFilterSearchForm(),
              ),
            ),
            Expanded(flex: 3, child: DesktopProductTable()),
          ],
        );
      },
    );
  }
}

///todo: print recept
///todo: reports for whatsapp
///todo: add payment methods (cash, checks, credit card, bank transfer)
