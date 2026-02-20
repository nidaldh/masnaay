import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/purchase_order_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class PurchaseReportListItem extends StatelessWidget {
  final PurchasesListItemModel purchase;
  final Function(PurchasesListItemModel) onPurchaseTap;

  const PurchaseReportListItem({
    super.key,
    required this.purchase,
    required this.onPurchaseTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDiscount = (purchase.discount ?? 0) > 0;

    return Card(
      child: ListTile(
        title: Text(
          purchase.contactName,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: Sizes.height_4),
            Text(
              '${'date'.tr()}: ${dateFormatter.format(purchase.date)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(150),
              ),
            ),
            SizedBox(height: Sizes.height_2),
            Text(
              '${'total'.tr()}: ${purchase.total.toStringAsFixed(2)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (hasDiscount) ...[
              SizedBox(height: Sizes.height_2),
              Text(
                '${'discount'.tr()}: ${purchase.discount!.toStringAsFixed(2)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        trailing: IconButton(
          icon: Icon(
            Icons.info_outline,
            color: theme.colorScheme.primary,
          ),
          tooltip: 'viewPurchaseInfo'.tr(),
          onPressed: () => onPurchaseTap(purchase),
        ),
        onTap: () => onPurchaseTap(purchase),
        selected: false,
      ),
    );
  }
}
