import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/invoice_table.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class CartCard extends StatelessWidget {
  const CartCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Use Consumer to listen for product list and error changes
            Expanded(
              child: Consumer<SalesProvider>(
                builder: (context, salesProvider, child) {
                  if (salesProvider.selectedProducts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 48,
                            color: theme.colorScheme.onSurface.withOpacity(0.3),
                          ),
                          SizedBox(height: Sizes.height_16),
                          Text(
                            'cart_empty'.tr(),
                            style: textTheme.titleMedium?.copyWith(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                          SizedBox(height: Sizes.height_8),
                          Text(
                            'cart_use_search'.tr(),
                            style: textTheme.bodyMedium?.copyWith(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.4),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  // Display cart content if products exist
                  return Column(
                    children: [
                      // Display error message if any (specific to cart context if needed)
                      if (salesProvider.errorMessages != null)
                        Card(
                          color: Colors.red.withAlpha(200),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(Sizes.radius_10),
                          ),
                          margin: EdgeInsets.only(bottom: Sizes.height_16),
                          child: Padding(
                            padding: EdgeInsets.all(Sizes.paddingAll_16),
                            child: Text(
                              salesProvider.errorMessages!,
                              style: textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        child: InvoiceTable<ProductModel>(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
