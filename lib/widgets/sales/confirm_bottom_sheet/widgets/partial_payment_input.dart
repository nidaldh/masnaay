import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import '../utils/confirm_sheet_styles.dart';
import '../utils/confirm_sheet_utils.dart';

/// Partial payment input section
///
/// Shows animated input field for partial payment amount and
/// displays remaining amount with appropriate status indicators
class PartialPaymentInput extends StatelessWidget {
  /// Payment provider containing amount controllers and calculations
  final BasePaymentProvider provider;

  /// Whether partial payment is selected
  final bool isPartialPayment;

  /// Whether to use compact layout
  final bool compactLayout;

  /// Callback when input value changes
  final VoidCallback? onChanged;

  const PartialPaymentInput({
    super.key,
    required this.provider,
    required this.isPartialPayment,
    required this.compactLayout,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: isPartialPayment ? null : 0,
      child: isPartialPayment
          ? _buildInputContent(context)
          : const SizedBox.shrink(),
    );
  }

  /// Builds the input content when partial payment is selected
  Widget _buildInputContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: Sizes.height_16),
        CustomizedInputField(
          controller: provider.cashAmountController,
          labelText: 'paidAmountLabel'.tr(),
          keyboardType: TextInputType.number,
          errorText: provider.errorMessages,
          onChanged: (value) {
            onChanged?.call();
            // Also update payment method amount if Cash method is available
            final cashMethod = provider.getPaymentMethodById(
              provider.selectedPaymentMethodId ?? 0,
            );
            if (cashMethod != null && cashMethod.isCash()) {
              final amount = num.tryParse(value) ?? 0;
              provider.setPaymentMethodAmount(cashMethod.id, amount);
            }
          },
        ),
        SizedBox(height: Sizes.height_8),
        _buildRemainingAmountDisplay(context),
      ],
    );
  }

  /// Builds the remaining amount display with status indicator
  Widget _buildRemainingAmountDisplay(BuildContext context) {
    final remainingAmount = provider.newBalance;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      decoration: ConfirmSheetStyles.remainingAmountDecoration(remainingAmount),
      child: Row(
        children: [
          Icon(
            ConfirmSheetUtils.getRemainingAmountIcon(remainingAmount),
            color: ConfirmSheetUtils.getRemainingAmountColor(remainingAmount),
            size: Sizes.iconSize_20,
          ),
          SizedBox(width: Sizes.width_5),
          Expanded(
            child: Text(
              '${'remainingAmount'.tr()}: ${ConfirmSheetUtils.formatAmount(remainingAmount)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: ConfirmSheetUtils.getRemainingAmountColor(
                        remainingAmount),
                    fontSize:
                        compactLayout ? Sizes.textSize_12 : Sizes.textSize_14,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
