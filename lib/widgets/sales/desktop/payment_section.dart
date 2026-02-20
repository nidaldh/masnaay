import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';
import 'package:easy_localization/easy_localization.dart';

/// Define PaymentState enum
enum PaymentState { fullyPaid, partiallyPaid, notPaid }

/// Component for displaying payment options and handling payment logic
class PaymentSection extends StatelessWidget {
  final SalesProvider provider;
  final bool compactLayout;
  final PaymentState paymentState;
  final ValueChanged<PaymentState> onPaymentStateChanged;

  const PaymentSection({
    super.key,
    required this.provider,
    required this.compactLayout,
    required this.paymentState,
    required this.onPaymentStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Show payment section if required amount > 0 OR if it's explicitly set to NotPaid (to show contact warning)
    if (provider.requiredAmount <= 0 && paymentState != PaymentState.notPaid) {
      // If amount is zero or less, and not in "Not Paid" state, check if fully paid callback needs to be triggered
      if (paymentState != PaymentState.fullyPaid) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onPaymentStateChanged(PaymentState.fullyPaid);
        });
      }
      return SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: OrderSummaryUtils.getSectionDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderSummaryUtils.buildSectionHeader(
              context, "payment_options_title".tr(), Icons.payments_outlined),

          _buildPaymentInfoCards(context),

          _buildPaymentOptions(context),

          _buildNotPaidWarning(context), // Warning for "Not Paid" if no contact

          _buildPartialPaymentFields(context),
        ],
      ),
    );
  }

  Widget _buildPaymentInfoCards(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Row(
      children: [
        // Required amount card
        Expanded(
          child: Container(
            padding: EdgeInsets.all(
                compactLayout ? Sizes.paddingAll_10 : Sizes.paddingAll_12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Row(
              children: [
                Icon(Icons.shopping_cart,
                    color: theme.colorScheme.primary, size: Sizes.iconSize_20),
                SizedBox(width: Sizes.width_8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "required_amount".tr(),
                      style: textTheme.labelMedium,
                    ),
                    Text(
                      numberFormatter.format(provider.requiredAmount),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        SizedBox(width: Sizes.width_8),

        // Paid amount card
        Expanded(
          child: Container(
            padding: EdgeInsets.all(
                compactLayout ? Sizes.paddingAll_10 : Sizes.paddingAll_12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Row(
              children: [
                Icon(Icons.payments_outlined,
                    color: theme.colorScheme.primary, size: Sizes.iconSize_20),
                SizedBox(width: Sizes.width_8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "paid_amount_label".tr(),
                      style: textTheme.labelMedium,
                    ),
                    Text(
                      numberFormatter.format(provider.paymentTotal),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOptions(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.height_12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
        child: Column(
          children: [
            // Full payment option
            InkWell(
              onTap: () => onPaymentStateChanged(PaymentState.fullyPaid),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_12,
                  vertical:
                      compactLayout ? Sizes.paddingAll_10 : Sizes.paddingAll_12,
                ),
                decoration: BoxDecoration(
                  color: paymentState == PaymentState.fullyPaid
                      ? theme.colorScheme.primary.withAlpha(20)
                      : null,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Sizes.radius_8),
                    topRight: Radius.circular(Sizes.radius_8),
                  ),
                ),
                child: Row(
                  children: [
                    Radio<PaymentState>(
                      value: PaymentState.fullyPaid,
                      groupValue: paymentState,
                      onChanged: (value) =>
                          onPaymentStateChanged(PaymentState.fullyPaid),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      activeColor: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      "cash_payment".tr(),
                      style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: paymentState == PaymentState.fullyPaid
                              ? theme.colorScheme.primary
                              : null),
                    ),
                    Spacer(),
                    Icon(
                      Icons.check_circle,
                      color: paymentState == PaymentState.fullyPaid
                          ? theme.colorScheme.primary
                          : theme.disabledColor,
                      size: Sizes.iconSize_20,
                    ),
                  ],
                ),
              ),
            ),

            Divider(height: 1, thickness: 1, indent: 0, endIndent: 0),

            // Partial payment option
            InkWell(
              onTap: () => onPaymentStateChanged(PaymentState.partiallyPaid),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_12,
                  vertical:
                      compactLayout ? Sizes.paddingAll_10 : Sizes.paddingAll_12,
                ),
                decoration: BoxDecoration(
                  color: paymentState == PaymentState.partiallyPaid
                      ? theme.colorScheme.primary.withAlpha(20)
                      : null,
                ),
                child: Row(
                  children: [
                    Radio<PaymentState>(
                      value: PaymentState.partiallyPaid,
                      groupValue: paymentState,
                      onChanged: (value) =>
                          onPaymentStateChanged(PaymentState.partiallyPaid),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      activeColor: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      "partial_payment_option_label".tr(),
                      style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: paymentState == PaymentState.partiallyPaid
                              ? theme.colorScheme.primary
                              : null),
                    ),
                    Spacer(),
                    Icon(
                      Icons.error_outline,
                      color: paymentState == PaymentState.partiallyPaid
                          ? theme.colorScheme.primary
                          : theme.disabledColor,
                      size: Sizes.iconSize_20,
                    ),
                  ],
                ),
              ),
            ),

            Divider(height: 1, thickness: 1, indent: 0, endIndent: 0),

            // Not Paid option
            InkWell(
              onTap: () => onPaymentStateChanged(PaymentState.notPaid),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_12,
                  vertical:
                      compactLayout ? Sizes.paddingAll_10 : Sizes.paddingAll_12,
                ),
                decoration: BoxDecoration(
                  color: paymentState == PaymentState.notPaid
                      ? theme.colorScheme.error.withAlpha(20)
                      : null,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(Sizes.radius_8),
                    bottomRight: Radius.circular(Sizes.radius_8),
                  ),
                ),
                child: Row(
                  children: [
                    Radio<PaymentState>(
                      value: PaymentState.notPaid,
                      groupValue: paymentState,
                      onChanged: (value) =>
                          onPaymentStateChanged(PaymentState.notPaid),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      activeColor: theme.colorScheme.error,
                    ),
                    SizedBox(width: 4),
                    Text(
                      "not_paid_option_label".tr(),
                      style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: paymentState == PaymentState.notPaid
                              ? theme.colorScheme.error
                              : null),
                    ),
                    Spacer(),
                    Icon(
                      Icons.money_off_csred_outlined,
                      color: paymentState == PaymentState.notPaid
                          ? theme.colorScheme.error
                          : theme.disabledColor,
                      size: Sizes.iconSize_20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotPaidWarning(BuildContext context) {
    if (paymentState == PaymentState.notPaid &&
        provider.selectedContact == null) {
      final theme = Theme.of(context);
      final textTheme = theme.textTheme;
      return Container(
        margin: EdgeInsets.only(top: Sizes.height_10, bottom: Sizes.height_10),
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_12,
          vertical: Sizes.paddingAll_8,
        ),
        decoration: BoxDecoration(
          color: Colors.orange.withAlpha(15),
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          border: Border.all(color: Colors.orange.withAlpha(50)),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                color: Colors.orange, size: Sizes.iconSize_20),
            SizedBox(width: Sizes.width_8),
            Expanded(
              child: Text(
                "contact_required_for_not_paid_warning".tr(),
                style: textTheme.labelMedium
                    ?.copyWith(color: Colors.orange.shade900),
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox.shrink();
  }

  Widget _buildPartialPaymentFields(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    // Only show if partially paid and there's an amount to pay
    bool showPartialFields =
        paymentState == PaymentState.partiallyPaid && provider.requiredAmount > 0;

    return AnimatedContainer(
      duration: Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      height: showPartialFields ? null : 0,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(),
      child: showPartialFields
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cash amount input field
                CustomizedInputField(
                  controller: provider.cashAmountController,
                  labelText: "paid_amount_label".tr(),
                  keyboardType: TextInputType.number,
                  errorText: provider.errorMessages,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    prefixIcon:
                        Icon(Icons.payments, color: theme.colorScheme.primary),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_12,
                      vertical: compactLayout
                          ? Sizes.paddingAll_10
                          : Sizes.paddingAll_12,
                    ),
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                  ),
                  onChanged: (_) => provider.handleCashAmountChange(),
                ),
                SizedBox(height: Sizes.height_10),

                // Remaining amount indicator
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_12,
                    vertical: Sizes.paddingAll_8,
                  ),
                  decoration: BoxDecoration(
                    color: provider.remainingAmount < 0
                        ? Colors.red.withAlpha(15)
                        : Colors.green.withAlpha(15),
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                    border: Border.all(
                      color: provider.remainingAmount < 0
                          ? Colors.red.withAlpha(50)
                          : Colors.green.withAlpha(50),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        provider.remainingAmount < 0
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_outline,
                        color: provider.remainingAmount < 0
                            ? Colors.redAccent
                            : Colors.green,
                        size: Sizes.iconSize_20,
                      ),
                      SizedBox(width: Sizes.width_8),
                      Text(
                        provider.remainingAmount == 0
                            ? "amount_fully_settled_text".tr()
                            : "remaining".tr(args: [
                                numberFormatter.format(
                                    provider.remainingAmount.abs())
                              ]),
                        style: textTheme.labelLarge?.copyWith(
                          color: provider.remainingAmount < 0
                              ? Colors.redAccent
                              : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Customer warning for partial payment (if no contact selected)
                if (provider.selectedContact == null)
                  Container(
                    margin: EdgeInsets.only(top: Sizes.height_10),
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_12,
                      vertical: Sizes.paddingAll_8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withAlpha(15),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                      border: Border.all(color: Colors.orange.withAlpha(50)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: Colors.orange, size: Sizes.iconSize_20),
                        SizedBox(width: Sizes.width_8),
                        Expanded(
                          child: Text(
                            "partial_payment_customer_selection_warning".tr(),
                            style: textTheme.labelMedium
                                ?.copyWith(color: Colors.orange.shade900),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            )
          : SizedBox.shrink(),
    );
  }
}
