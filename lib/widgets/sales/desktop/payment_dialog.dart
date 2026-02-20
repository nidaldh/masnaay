import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/widgets/payment/multi_payment_method_widget.dart';
import 'package:mahaly/widgets/sales/desktop/order_action_section.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';

class PaymentDialog extends StatefulWidget {
  final SalesProvider provider;
  final dynamic orderId;

  const PaymentDialog({
    super.key,
    required this.provider,
    this.orderId,
  });

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  @override
  void initState() {
    super.initState();
    // Clear any previous payment state to start fresh
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.provider.clearPaymentState();
    });
    // Load available payment methods if not already loaded
    if (widget.provider.availablePaymentMethods.isEmpty) {
      widget.provider.loadPaymentMethods().then((_) {
        _initializeDefaultPayment();
      });
    } else {
      _initializeDefaultPayment();
    }
  }

  void _initializeDefaultPayment() {
    // If only one payment method is available, auto-add it with the required amount
    if (widget.provider.availablePaymentMethods.length == 1 &&
        widget.provider.paymentMethodAmounts.isEmpty) {
      final method = widget.provider.availablePaymentMethods.first;
      widget.provider
          .setPaymentMethodAmount(method.id, widget.provider.requiredAmount);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      child: Container(
        width: 1000,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: 1000,
        ),
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'completePaymentProcess'.tr(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            Consumer<SalesProvider>(
              builder: (context, provider, child) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Right Column (Payment Methods)
                            Expanded(
                              flex: 6,
                              child: SingleChildScrollView(
                                child: MultiPaymentMethodWidget(
                                  provider: provider,
                                  showSelector: true,
                                ),
                              ),
                            ),
                            const VerticalDivider(width: 48),

                            Expanded(
                              flex: 4,
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: Sizes.height_16,
                                  children: [
                                    _buildStateWarnings(context, provider),
                                    _buildPaymentSummary(context, provider),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    SizedBox(height: Sizes.height_12),
                    OrderActionSection(
                      provider: provider,
                      compactLayout: false,
                      paymentState: provider.derivedPaymentState,
                      orderId: widget.orderId,
                      onOrderProcessed: () {
                        if (mounted) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSummary(BuildContext context, SalesProvider provider) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          _buildSummaryRow(
            context,
            'requiredAmount'.tr(),
            provider.requiredAmount,
            style: textTheme.bodyLarge,
          ),
          Divider(height: Sizes.height_24),
          _buildSummaryRow(
            context,
            'totalPaid'.tr(),
            provider.paymentTotal,
            valueColor: theme.colorScheme.primary,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: Sizes.height_12),
          _buildSummaryRow(
            context,
            provider.remainingAmount >= -0.01
                ? 'remaining'.tr()
                : 'change'.tr(),
            provider.remainingAmount.abs(),
            valueColor: provider.remainingAmount > 0.01
                ? theme.colorScheme.error
                : Colors.green,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    num value, {
    Color? valueColor,
    TextStyle? style,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style ?? Theme.of(context).textTheme.bodyMedium),
        Text(
          numberFormatter.format(value),
          style: style?.copyWith(color: valueColor) ??
              Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: valueColor),
        ),
      ],
    );
  }

  Widget _buildStateWarnings(BuildContext context, SalesProvider provider) {
    final state = provider.derivedPaymentState;

    return Column(
      children: [
        if (state == PaymentState.notPaid && provider.selectedContact == null)
          _buildWarning(context, "contactRequiredForNotPaidWarning".tr()),
        if (state == PaymentState.partiallyPaid &&
            provider.selectedContact == null)
          _buildWarning(context, "partialPaymentCustomerSelectionWarning".tr()),
        if (provider.remainingAmount < -0.01)
          _buildNote(context, "changeWillBeGivenToCustomer".tr()),
      ],
    );
  }

  Widget _buildWarning(BuildContext context, String message) {
    return Container(
      margin: EdgeInsets.only(top: Sizes.height_16),
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded,
              color: Colors.orange, size: Sizes.iconSize_20),
          SizedBox(width: Sizes.width_8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: Colors.orange.shade900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNote(BuildContext context, String message) {
    return Container(
      margin: EdgeInsets.only(top: Sizes.height_16),
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue, size: Sizes.iconSize_20),
          SizedBox(width: Sizes.width_8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: Colors.blue.shade900),
            ),
          ),
        ],
      ),
    );
  }
}
