import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class SalesReportSummaryWidget extends StatelessWidget {
  final double totalSales;
  final double paidSales;
  final double unpaidSales;
  final int ordersCount;

  const SalesReportSummaryWidget({
    super.key,
    required this.totalSales,
    required this.paidSales,
    required this.unpaidSales,
    required this.ordersCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.bar_chart, color: theme.colorScheme.primary),
            SizedBox(width: Sizes.width_8),
            Text(
              'salesSummary'.tr(),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              '$ordersCount ',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem(
              context: context,
              icon: Icons.attach_money,
              label: 'total'.tr(),
              value: numberFormatter.format(totalSales),
              color: theme.colorScheme.primary,
            ),
            _buildSummaryItem(
              context: context,
              icon: Icons.warning,
              label: 'debt'.tr(),
              value: numberFormatter.format(unpaidSales),
              color: Colors.red,
            ),
          ],
        ),
      ],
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
