import 'package:flutter/material.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseTypeToggle extends StatelessWidget {
  final PurchaseProvider provider;
  final bool isCompact;

  const PurchaseTypeToggle({
    super.key,
    required this.provider,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(
        'purchaseWithoutProducts'.tr(),
        style: Theme.of(context)
            .textTheme
            .bodyLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        'purchaseWithoutProductsHint'.tr(),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      value: !provider.hasProducts,
      onChanged: provider.toggleHasProducts,
      activeThumbColor: Theme.of(context).colorScheme.primary,
      contentPadding: isCompact
          ? EdgeInsets.symmetric(horizontal: Sizes.paddingAll_8)
          : null,
    );
  }
}
