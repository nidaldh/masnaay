import 'package:flutter/material.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseReportSummaryWidget extends StatelessWidget {
  final num totalPurchases;
  final int purchasesCount;

  const PurchaseReportSummaryWidget({
    super.key,
    required this.totalPurchases,
    required this.purchasesCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'totalPurchases'.tr(),
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '${'purchaseCount'.tr()}: $purchasesCount',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          SizedBox(height: Sizes.height_8),
          Row(
            children: [
              Text(
                numberFormatter.format(totalPurchases),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
