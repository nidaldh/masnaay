import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import '../utils/confirm_sheet_styles.dart';
import '../utils/confirm_sheet_utils.dart';

/// Credit usage notification widget
///
/// Displays a green banner when customer credit is being applied
/// to the current transaction with detailed information
class CreditUsageNotification extends StatelessWidget {
  /// Payment provider containing credit information
  final BasePaymentProvider provider;

  const CreditUsageNotification({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    // Only show if there's a selected contact with credit
    if (provider.selectedContact == null || provider.contactCredit <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.only(
        top: Sizes.height_5,
        bottom: Sizes.height_8,
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_10),
      decoration: ConfirmSheetStyles.successDecoration(),
      child: Row(
        children: [
          Icon(
            Icons.account_balance_wallet,
            color: Colors.green,
            size: Sizes.iconSize_20,
          ),
          SizedBox(width: Sizes.width_8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'useCustomerCredit'.tr(),
                  style: ConfirmSheetStyles.successTextStyle(context),
                ),
                SizedBox(height: Sizes.height_2),
                Text(
                  'creditUsedMessage'.tr(args: [
                    ConfirmSheetUtils.formatAmount(provider.contactCredit)
                  ]),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: Sizes.textSize_12,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
