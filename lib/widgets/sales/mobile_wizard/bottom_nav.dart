import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';

class MobileWizardBottomNav extends StatelessWidget {
  final bool canGoBack;
  final bool canGoNext;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final bool isLastStep;
  final SalesProvider provider;
  final dynamic orderId;

  const MobileWizardBottomNav({
    super.key,
    required this.canGoBack,
    required this.canGoNext,
    required this.onBack,
    required this.onNext,
    required this.isLastStep,
    required this.provider,
    this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.15),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, -Sizes.offset_2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: Sizes.width_120,
            child: OutlinedButton(
              onPressed: canGoBack ? onBack : null,
              child: Text('goBack'.tr()),
            ),
          ),
          SizedBox(width: Sizes.width_8),
          Expanded(
            child: SizedBox(
              height: Sizes.height_45,
              child: FilledButton(
                onPressed: canGoNext ? onNext : null,
                child: Text('nextPage'.tr()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
