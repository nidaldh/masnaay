import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

// This widget is now deprecated in favor of the new PurchaseHeroSection and PurchaseFinancialBreakdown
// It's kept for backward compatibility but should not be used in new implementations
@Deprecated('Use PurchaseHeroSection and PurchaseFinancialBreakdown instead')
class PurchaseInfoCard extends StatelessWidget {
  final PurchaseModel? purchaseData;

  const PurchaseInfoCard({
    super.key,
    required this.purchaseData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: Sizes.elevation_1,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_5),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.calendar_today, size: Sizes.iconSize_20),
              title: Text('date'.tr()),
              trailing: Text(
                purchaseData?.date ?? '',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.primaryColor,
                ),
              ),
            ),
            if (purchaseData?.discount != null && purchaseData!.discount! > 0)
              ListTile(
                leading: Icon(Icons.money, size: Sizes.iconSize_20),
                title: Text('subtotalBeforeDiscount'.tr()),
                trailing: Text(
                  numberFormatter.format(purchaseData?.subtotal ?? 0),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.primaryColor,
                  ),
                ),
              ),
            if (purchaseData?.discount != null && purchaseData!.discount! > 0)
              ListTile(
                leading: Icon(Icons.discount, size: Sizes.iconSize_20),
                title: Text('discount'.tr()),
                trailing: Text(
                  numberFormatter.format(purchaseData?.discount ?? 0),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.primaryColor,
                  ),
                ),
              ),
            ListTile(
              leading: Icon(Icons.attach_money, size: Sizes.iconSize_20),
              title: Text('finalTotal'.tr()),
              trailing: Text(
                numberFormatter.format(purchaseData?.total ?? 0),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (purchaseData?.notes?.isNotEmpty ?? false) ...[
              ListTile(
                leading: Icon(Icons.note, size: Sizes.iconSize_20),
                title: Text('notes'.tr()),
                subtitle: Text(
                  purchaseData!.notes!,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.primaryColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
