import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import '../utils/confirm_sheet_styles.dart';
import '../utils/confirm_sheet_utils.dart';

/// Payment summary cards displaying unpaid and paid amounts
///
/// Shows two cards side by side with required amount and paid amount
/// information. Only displays when there are unpaid amounts.
class PaymentSummaryCards extends StatelessWidget {
  /// Payment provider containing amount information
  final BasePaymentProvider provider;

  final bool compactLayout;

  const PaymentSummaryCards({
    super.key,
    required this.provider,
    required this.compactLayout,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.newBalance <= 0) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Expanded(
          child: _buildRequiredAmountCard(context),
        ),
      ],
    );
  }

  /// Builds the required amount card
  Widget _buildRequiredAmountCard(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: Sizes.height_10),
      padding: EdgeInsets.all(
        compactLayout ? Sizes.paddingAll_8 : Sizes.paddingAll_12,
      ),
      decoration: ConfirmSheetStyles.cardDecoration(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'requiredAmount'.tr(),
            style: ConfirmSheetStyles.cardSubtitleStyle(context, compactLayout),
          ),
          Text(
            ConfirmSheetUtils.formatAmount(provider.newBalance),
            style: ConfirmSheetStyles.cardValueStyle(context, compactLayout),
          ),
        ],
      ),
    );
  }
}
