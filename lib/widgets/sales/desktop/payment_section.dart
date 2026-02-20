import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/widgets/payment_options_section.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:easy_localization/easy_localization.dart';

/// Component for displaying payment options and handling payment logic
class PaymentSection extends StatelessWidget {
  final SalesProvider provider;
  final bool compactLayout;
  final PaymentState paymentState;
  final ValueChanged<PaymentState> onPaymentStateChanged;
  final dynamic orderId;

  const PaymentSection({
    super.key,
    required this.provider,
    required this.compactLayout,
    required this.paymentState,
    required this.onPaymentStateChanged,
    this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    // Hide payment section when editing an order
    if (orderId != null) {
      return SizedBox.shrink();
    }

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
              context, "paymentOptionsTitle".tr(), Icons.payments_outlined),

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
      spacing: Sizes.width_10,
      children: [
        // Required amount card
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.shopping_cart,
                  color: theme.colorScheme.primary,
                  // size: Sizes.iconSize_14,
                ),
                SizedBox(width: Sizes.width_8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "requiredAmount".tr(),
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

        // Paid amount card
        Expanded(
          child: Container(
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
                      "paidAmountLabel".tr(),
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
    return PaymentOptionsSection(
      provider: provider,
      totalAmount: provider.requiredAmount,
      paymentType: paymentState,
      onPaymentTypeChanged: (paymentType) {
        onPaymentStateChanged(paymentType);
      },
      compactLayout: compactLayout,
      showNotPaidOption: true, // Enable the not paid option for desktop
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
                "contactRequiredForNotPaidWarning".tr(),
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
    bool showPartialFields = paymentState == PaymentState.partiallyPaid &&
        provider.requiredAmount > 0;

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
                  labelText: "paidAmountLabel".tr(),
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
                            ? "amountFullySettledText".tr()
                            : "remaining".tr(args: [
                                numberFormatter
                                    .format(provider.remainingAmount.abs())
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
                            "partialPaymentCustomerSelectionWarning".tr(),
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
