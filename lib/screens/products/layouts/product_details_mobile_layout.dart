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

class ProductDetailsMobileLayout extends StatelessWidget {
  final ProductModel product;
  final ProductSales? productSales;
  final List<ProductModel> variations;
  final List<ProductAttribute> attributeDefinitions;
  final bool isLoading;
  final VoidCallback onKpiTap;

  const ProductDetailsMobileLayout({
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
    final estimatedProfit =
        totalSales - (totalQuantity * (product.costPrice ?? 0));

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.p16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProductInfoCard(product: product),
          SizedBox(height: Sizes.p16),
          ProductActionButtons(product: product),
          SizedBox(height: Sizes.p24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'سجل المبيعات',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
              ),
              Text(
                '(آخر 30 يوم)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                      fontFamily: 'Cairo',
                    ),
              ),
            ],
          ),
          SizedBox(height: Sizes.p8),
          ProductKpiCards(
            totalQuantity: totalQuantity,
            totalSales: totalSales,
            estimatedProfit: estimatedProfit,
            onTap: onKpiTap,
          ),
          SizedBox(height: Sizes.p24),
          if (product.isParent && variations.isNotEmpty) ...[
            Text(
              'variations'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
            ),
            SizedBox(height: Sizes.p8),
            ProductVariationsSection(
              variations: variations,
              attributeDefinitions: attributeDefinitions,
            ),
            SizedBox(height: Sizes.p24),
          ],
          Text(
            'history'.tr(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
          ),
          SizedBox(height: Sizes.p8),
          ProductHistorySection(productId: product.id),
        ],
      ),
    );
  }
}
