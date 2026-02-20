import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/utils/sizes.dart';

class ProductsSalesSummaryCard extends StatelessWidget {
  final ProductsSalesModel? productSalesSummaries;
  final Function(num) formatCurrency;

  const ProductsSalesSummaryCard({
    super.key,
    required this.productSalesSummaries,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    if (productSalesSummaries == null) {
      return const SizedBox.shrink();
    }

    // Calculate total values for summary
    double totalSales = 0;
    int totalItems = 0;

    for (var product in productSalesSummaries!.productsSales) {
      totalSales += product.totalSales;
      totalItems += product.totalQuantity;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'salesSummary'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[800],
                  ),
            ),
            Divider(height: Sizes.height_24),
            _buildStatItem(context, 'totalSales'.tr(),
                formatCurrency(totalSales), Icons.money, Colors.green[700]!),
            SizedBox(height: Sizes.height_12),
            _buildStatItem(
                context,
                'productCount'.tr(),
                productSalesSummaries!.productsSales.length.toString(),
                Icons.category,
                Colors.purple[700]!),
            SizedBox(height: Sizes.height_12),
            _buildStatItem(context, 'totalQuantitySold'.tr(),
                totalItems.toString(), Icons.shopping_cart, Colors.blue[700]!),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value,
      IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(Sizes.paddingAll_8),
          decoration: BoxDecoration(
            color: color.withAlpha(10),
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          child: Icon(icon, color: color, size: Sizes.iconSize_20),
        ),
        SizedBox(width: Sizes.width_12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.blueGrey[600],
                    ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey[800],
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
