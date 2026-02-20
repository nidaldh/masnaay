import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/sales_manual_entry_fields.dart';

class ManualStep extends StatelessWidget {
  final SalesProvider provider;

  const ManualStep({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Sizes.height_8,
        children: [
          Card(
            elevation: 2,
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.edit_note,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      SizedBox(width: Sizes.width_8),
                      Text(
                        'manualEntryMode'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: Sizes.height_8),
                  Text(
                    'salesEnterTotalAndNotes'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          SalesManualEntryFields(provider: provider),
          _PreviewSummary(provider: provider),
        ],
      ),
    );
  }
}

class _PreviewSummary extends StatelessWidget {
  final SalesProvider provider;

  const _PreviewSummary({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Sizes.radius_12),
        ),
        child: Column(
          children: [
            _row(context, 'subtotal'.tr(), provider.getTotalPrice),
            if (provider.discountAmount > 0)
              _row(context, 'discount'.tr(), -provider.discountAmount,
                  color: Theme.of(context).colorScheme.error),
            if (provider.netTotalPrice != provider.getTotalPrice)
              _row(context, 'netTotal'.tr(), provider.netTotalPrice,
                  weight: FontWeight.bold),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String k, num v,
      {Color? color, FontWeight? weight}) {
    final prefix = v < 0 ? '-' : '';
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: Theme.of(context).textTheme.bodyMedium),
          Text('$prefix${v.abs()}',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: color, fontWeight: weight)),
        ],
      ),
    );
  }
}
