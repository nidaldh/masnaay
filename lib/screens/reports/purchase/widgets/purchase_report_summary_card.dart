import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/purchase_order_model.dart';
import 'package:mahaly/utils/sizes.dart';

class PurchaseReportSummaryCard extends StatelessWidget {
  final double totalPurchases;
  final int purchasesCount;
  final List<PurchasesListItemModel> purchases;
  final Function(num) formatCurrency;

  const PurchaseReportSummaryCard({
    super.key,
    required this.totalPurchases,
    required this.purchasesCount,
    required this.purchases,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate total discounts
    final totalDiscounts = purchases.fold<double>(
      0.0,
      (sum, purchase) => sum + (purchase.discount ?? 0),
    );

    final hasDiscounts = totalDiscounts > 0;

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
              'purchaseSummary'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[800],
                  ),
            ),
            Divider(height: Sizes.height_24),
            _buildStatItem(
              context,
              'totalPurchases'.tr(),
              formatCurrency(totalPurchases),
              Icons.money,
              Colors.green[700]!,
            ),
            SizedBox(height: Sizes.height_12),
            _buildStatItem(
              context,
              'purchasesCount'.tr(),
              purchasesCount.toString(),
              Icons.receipt_long,
              Colors.purple[700]!,
            ),
            if (hasDiscounts) ...[
              SizedBox(height: Sizes.height_12),
              _buildStatItem(
                context,
                'discount'.tr(),
                formatCurrency(totalDiscounts),
                Icons.discount,
                Colors.orange[700]!,
              ),
            ],
            SizedBox(height: Sizes.height_12),
            _buildStatItem(
              context,
              'averagePurchase'.tr(),
              formatCurrency(
                  purchasesCount > 0 ? totalPurchases / purchasesCount : 0),
              Icons.analytics,
              Colors.blue[700]!,
            ),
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
