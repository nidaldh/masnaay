import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';

/// Header section of the confirm bottom sheet
///
/// Contains the title and a summary icon that shows payment details
/// when tapped. Follows UI rules for theming and localization.
class SheetHeader extends StatelessWidget {
  /// Localization key for the title text
  final String titleKey;

  /// Total amount to display in summary
  final num totalAmount;

  /// Whether to use compact layout
  final bool compactLayout;

  const SheetHeader({
    super.key,
    required this.titleKey,
    required this.totalAmount,
    required this.compactLayout,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            titleKey.tr(),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: compactLayout ? Sizes.textSize_18 : Sizes.textSize_20,
            ),
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.receipt_outlined,
            color: theme.primaryColor,
            size: Sizes.iconSize_20,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          onPressed: () => _showPaymentSummary(context),
        ),
      ],
    );
  }

  /// Shows payment summary dialog
  void _showPaymentSummary(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('paymentSummary'.tr()),
        content: Text(
          '${'totalAmount'.tr()}: ${numberFormatter.format(totalAmount)}',
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16,
          vertical: Sizes.paddingAll_8,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('close'.tr()),
          ),
        ],
      ),
    );
  }
}
