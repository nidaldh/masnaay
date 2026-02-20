import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import '../utils/confirm_sheet_styles.dart';
import '../utils/confirm_sheet_utils.dart';
import '../types/confirm_sheet_types.dart';

/// Payment options section with full/partial/not paid payment selection
///
/// Provides radio button interface for selecting between full payment,
/// partial payment, and not paid options with appropriate visual feedback
class PaymentOptionsSection extends StatelessWidget {
  /// Payment provider for accessing cash amount controller
  final BasePaymentProvider provider;

  /// Total amount for the transaction
  final num totalAmount;

  /// Current payment type selection state
  final PaymentState paymentType;

  /// Callback when payment type changes
  final PaymentTypeCallback onPaymentTypeChanged;

  /// Whether to use compact layout
  final bool compactLayout;

  /// Whether to show the "not paid" option (optional, defaults to false)
  final bool showNotPaidOption;

  const PaymentOptionsSection({
    super.key,
    required this.provider,
    required this.totalAmount,
    required this.paymentType,
    required this.onPaymentTypeChanged,
    required this.compactLayout,
    this.showNotPaidOption = true,
  });

  @override
  Widget build(BuildContext context) {
    // Only show if payment options should be displayed
    if (!ConfirmSheetUtils.shouldShowPaymentOptions(provider, totalAmount)) {
      return const SizedBox.shrink();
    }

    // Only show if there are unpaid amounts
    if (provider.newBalance <= 0) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: compactLayout ? Sizes.height_8 : Sizes.height_16),
        Text(
          'paymentOptionsTitle'.tr(),
          style: ConfirmSheetStyles.sectionTitleStyle(context),
        ),
        SizedBox(height: Sizes.height_8),
        Container(
          decoration: ConfirmSheetStyles.paymentOptionsDecoration(context),
          child: Column(
            children: [
              _buildFullPaymentOption(context),
              Divider(height: Sizes.size_1, thickness: Sizes.size_1),
              _buildPartialPaymentOption(context),
              if (showNotPaidOption)
                ...[
                Divider(height: Sizes.size_1, thickness: Sizes.size_1),
                _buildNotPaidOption(context),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the full payment option
  Widget _buildFullPaymentOption(BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = paymentType == PaymentState.fullyPaid;

    return InkWell(
      onTap: () => onPaymentTypeChanged(PaymentState.fullyPaid),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_12,
          vertical: compactLayout ? Sizes.paddingAll_8 : Sizes.paddingAll_12,
        ),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor.withAlpha(10) : null,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(Sizes.radius_8),
            topRight: Radius.circular(Sizes.radius_8),
          ),
        ),
        child: Row(
          children: [
            Radio<PaymentState>(
              value: PaymentState.fullyPaid,
              groupValue: paymentType,
              onChanged: (value) =>
                  onPaymentTypeChanged(PaymentState.fullyPaid),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              activeColor: theme.primaryColor,
            ),
            Text(
              PaymentState.fullyPaid.localizationKey.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize:
                        compactLayout ? Sizes.textSize_14 : Sizes.textSize_14,
                  ),
            ),
            const Spacer(),
            Icon(
              Icons.check_circle,
              color: isSelected ? theme.primaryColor : Colors.transparent,
              size: Sizes.iconSize_20,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the partial payment option
  Widget _buildPartialPaymentOption(BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = paymentType == PaymentState.partiallyPaid;

    return InkWell(
      onTap: () => _handlePartialPaymentSelection(),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_12,
          vertical: compactLayout ? Sizes.paddingAll_8 : Sizes.paddingAll_12,
        ),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor.withAlpha(10) : null,
          borderRadius: showNotPaidOption
              ? null
              : BorderRadius.only(
                  bottomLeft: Radius.circular(Sizes.radius_8),
                  bottomRight: Radius.circular(Sizes.radius_8),
                ),
        ),
        child: Row(
          children: [
            Radio<PaymentState>(
              value: PaymentState.partiallyPaid,
              groupValue: paymentType,
              onChanged: (value) => _handlePartialPaymentSelection(),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              activeColor: theme.primaryColor,
            ),
            Text(
              PaymentState.partiallyPaid.localizationKey.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize:
                        compactLayout ? Sizes.textSize_14 : Sizes.textSize_14,
                  ),
            ),
            const Spacer(),
            Icon(
              Icons.check_circle,
              color: isSelected ? theme.primaryColor : Colors.transparent,
              size: Sizes.iconSize_20,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the not paid option
  Widget _buildNotPaidOption(BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = paymentType == PaymentState.notPaid;

    return InkWell(
      onTap: () => onPaymentTypeChanged(PaymentState.notPaid),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_12,
          vertical: compactLayout ? Sizes.paddingAll_8 : Sizes.paddingAll_12,
        ),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.error.withAlpha(20) : null,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(Sizes.radius_8),
            bottomRight: Radius.circular(Sizes.radius_8),
          ),
        ),
        child: Row(
          children: [
            Radio<PaymentState>(
              value: PaymentState.notPaid,
              groupValue: paymentType,
              onChanged: (value) => onPaymentTypeChanged(PaymentState.notPaid),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              activeColor: theme.colorScheme.error,
            ),
            Text(
              PaymentState.notPaid.localizationKey.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize:
                        compactLayout ? Sizes.textSize_14 : Sizes.textSize_14,
                    color: isSelected ? theme.colorScheme.error : null,
                  ),
            ),
            const Spacer(),
            Icon(
              Icons.money_off_csred_outlined,
              color: isSelected ? theme.colorScheme.error : Colors.transparent,
              size: Sizes.iconSize_20,
            ),
          ],
        ),
      ),
    );
  }

  /// Handles partial payment selection and resets cash amount
  void _handlePartialPaymentSelection() {
    onPaymentTypeChanged(PaymentState.partiallyPaid);
    provider.cashAmountController.text = '0';
  }
}
