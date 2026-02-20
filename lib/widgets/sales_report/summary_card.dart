// filepath: /Users/nidaldh98/code/flutter/stocktaking/lib/widgets/sales_report/summary_card.dart
import 'package:flutter/material.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

/// A reusable card widget to display sales report summary data
class SalesReportSummaryCard extends StatelessWidget {
  final double totalSales;
  final double paidSales;
  final double unpaidSales;
  final int ordersCount;

  const SalesReportSummaryCard({
    super.key,
    required this.totalSales,
    required this.paidSales,
    required this.unpaidSales,
    required this.ordersCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: Sizes.elevation_3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, color: theme.colorScheme.primary),
                SizedBox(width: Sizes.width_8),
                Text(
                  'ملخص المبيعات',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '$ordersCount طلب',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            Divider(height: Sizes.height_25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  context: context,
                  icon: Icons.attach_money,
                  label: 'مجموع المبيعات',
                  value: numberFormatter.format(totalSales),
                  color: theme.colorScheme.primary,
                ),
                _buildSummaryItem(
                  context: context,
                  icon: Icons.check_circle,
                  label: 'المبيعات المسددة',
                  value: numberFormatter.format(paidSales),
                  color: Colors.green,
                ),
                _buildSummaryItem(
                  context: context,
                  icon: Icons.warning,
                  label: 'المبيعات غير المسددة',
                  value: numberFormatter.format(unpaidSales),
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
        SizedBox(height: Sizes.height_5),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
