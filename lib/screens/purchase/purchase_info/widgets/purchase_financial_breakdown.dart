import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseFinancialBreakdown extends StatelessWidget {
  final PurchaseModel? purchaseData;

  const PurchaseFinancialBreakdown({
    super.key,
    required this.purchaseData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (purchaseData == null) return const SizedBox.shrink();

    final hasDiscount =
        purchaseData!.discount != null && purchaseData!.discount! > 0;

    if (!hasDiscount) {
      // If no discount, don't show breakdown
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: Sizes.paddingAll_4,
              bottom: Sizes.paddingAll_12,
            ),
            child: Text(
              'financialBreakdown'.tr(),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Card(
            elevation: Sizes.elevation_2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                children: [
                  // Subtotal
                  _buildFinancialRow(
                    context,
                    icon: Icons.calculate,
                    label: 'subtotalBeforeDiscount'.tr(),
                    amount: purchaseData!.subtotal,
                    color: theme.colorScheme.onSurface.withAlpha(180),
                    isTotal: false,
                  ),

                  if (hasDiscount) ...[
                    SizedBox(height: Sizes.height_12),
                    _buildFinancialRow(
                      context,
                      icon: Icons.discount,
                      label: 'discount'.tr(),
                      amount: -purchaseData!.discount!,
                      color: Colors.orange,
                      isTotal: false,
                      isNegative: true,
                    ),
                    SizedBox(height: Sizes.height_16),
                    Divider(
                      thickness: 1,
                      color: theme.dividerColor.withAlpha(100),
                    ),
                    SizedBox(height: Sizes.height_16),
                  ],

                  // Final Total
                  _buildFinancialRow(
                    context,
                    icon: Icons.account_balance_wallet,
                    label: 'finalTotal'.tr(),
                    amount: purchaseData!.total,
                    color: theme.primaryColor,
                    isTotal: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required num amount,
    required Color color,
    required bool isTotal,
    bool isNegative = false,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isTotal ? Sizes.paddingAll_8 : Sizes.paddingAll_4,
        horizontal: Sizes.paddingAll_8,
      ),
      decoration: isTotal
          ? BoxDecoration(
              color: color.withAlpha(8),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
              border: Border.all(
                color: color.withAlpha(30),
                width: 1,
              ),
            )
          : null,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_8),
            decoration: BoxDecoration(
              color: color.withAlpha(15),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Icon(
              icon,
              size: isTotal ? Sizes.iconSize_20 : Sizes.iconSize_18,
              color: color,
            ),
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Text(
              label,
              style: isTotal
                  ? theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    )
                  : theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(200),
                      fontWeight: FontWeight.w500,
                    ),
            ),
          ),
          Text(
            '${isNegative ? '-' : ''}${numberFormatter.format(amount.abs())}',
            style: isTotal
                ? theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  )
                : theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isNegative ? Colors.orange : color,
                  ),
          ),
        ],
      ),
    );
  }
}
