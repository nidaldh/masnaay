import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/product_sales_model.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/screens/products/widgets/product_info_card.dart';
import 'package:mahaly/screens/products/widgets/product_kpi_cards.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/screens/products/widgets/product_history_tab.dart';
import 'package:mahaly/screens/products/widgets/product_variations_tab.dart';
import 'package:mahaly/screens/products/widgets/product_action_buttons.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductDetailsDesktopLayout extends StatelessWidget {
  final ProductModel product;
  final ProductSales? productSales;
  final List<ProductModel> variations;
  final List<ProductAttribute> attributeDefinitions;
  final bool isLoading;
  final VoidCallback onKpiTap;

  const ProductDetailsDesktopLayout({
    super.key,
    required this.product,
    required this.productSales,
    required this.variations,
    required this.attributeDefinitions,
    required this.isLoading,
    required this.onKpiTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final totalQuantity = productSales?.totalQuantity ?? 0;
    final totalSales = productSales?.totalSales ?? 0;
    // Estimated profit: Revenue - (Quantity * Current Cost)
    // Note: This is an estimation.
    final estimatedProfit =
        totalSales - (totalQuantity * (product.costPrice ?? 0));

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(Sizes.p24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                      ),
                      if (product.barcodes != null &&
                          product.barcodes!.isNotEmpty)
                        Text(
                          'الباركود: ${product.barcodes!.first}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                ProductActionButtons(product: product),
              ],
            ),
            SizedBox(height: Sizes.p24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Column 1 (Right): Product Info
                Expanded(
                  flex: 6,
                  child: ProductInfoCard(product: product),
                ),
                // Column 2 (Center): Variations (Conditional)
                if (product.isParent && variations.isNotEmpty) ...[
                  SizedBox(width: Sizes.p24),
                  Expanded(
                    flex: 11,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'variations'.tr(),
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                        ),
                        SizedBox(height: Sizes.p16),
                        ProductVariationsSection(
                          variations: variations,
                          attributeDefinitions: attributeDefinitions,
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(width: Sizes.p24),
                // Column 3 (Left): Stats & History
                Expanded(
                  flex: (product.isParent && variations.isNotEmpty) ? 7 : 11,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سجل المبيعات',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                      ),
                      SizedBox(height: Sizes.p16),
                      ProductKpiCards(
                        totalQuantity: totalQuantity,
                        totalSales: totalSales,
                        estimatedProfit: estimatedProfit,
                        onTap: onKpiTap,
                      ),
                      SizedBox(height: 32.r),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'history'.tr(),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                          ),
                        ],
                      ),
                      SizedBox(height: Sizes.p16),
                      ProductHistorySection(productId: product.id),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
