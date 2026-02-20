import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/widgets/payment_options_section.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/widgets/contact_warning.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/widgets/credit_usage_notification.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/widgets/payment_summary_cards.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/widgets/error_display.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/utils/confirm_sheet_utils.dart';
import 'package:mahaly/widgets/payment/multi_payment_method_widget.dart';
import 'package:mahaly/widgets/sales/check_form.dart';
import 'package:mahaly/widgets/payment/check_widgets.dart';

class ConfirmationStep extends StatefulWidget {
  final SalesProvider provider;
  final dynamic orderId;

  const ConfirmationStep({
    super.key,
    required this.provider,
    this.orderId,
  });

  @override
  State<ConfirmationStep> createState() => _ConfirmationStepState();
}

class _ConfirmationStepState extends State<ConfirmationStep> {
  PaymentState paymentType = PaymentState.fullyPaid;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final compactLayout = true; // Mobile layout is always compact

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'confirmSale'.tr(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          SizedBox(height: Sizes.height_16),

          // Error messages display
          if (ConfirmSheetUtils.hasValidationErrors(provider))
            ErrorDisplay(error: provider.errorMessages!),

          // Payment summary cards
          PaymentSummaryCards(
            provider: provider,
            compactLayout: compactLayout,
          ),

          // Credit usage notification
          CreditUsageNotification(provider: provider),

          // Payment options
          PaymentOptionsSection(
            provider: provider,
            totalAmount: provider.netTotalPrice,
            paymentType: paymentType,
            onPaymentTypeChanged: (type) => setState(() => paymentType = type),
            compactLayout: compactLayout,
          ),

          // Multi-payment widget
          if (paymentType == PaymentState.partiallyPaid) ...[
            MultiPaymentMethodWidget(provider: provider),
            SizedBox(height: Sizes.height_16),

            // Conditional Checks Section
            if (provider.isChecksMethodSelected) ...[
              CheckForm(paymentProvider: provider),
              buildChecksSection(Theme.of(context), provider),
              SizedBox(height: Sizes.height_16),
            ],
          ],

          // Contact warning for partial payment
          ContactWarning(
            provider: provider,
            isPartialPayment: paymentType == PaymentState.partiallyPaid ||
                paymentType == PaymentState.notPaid,
            showContactSection: true,
          ),

          SizedBox(height: Sizes.height_24),

          // Confirm button
          SizedBox(
            width: double.infinity,
            height: Sizes.height_50,
            child: ElevatedButton.icon(
              onPressed: _canSubmit() ? _handleConfirmation : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_12),
                ),
              ),
              icon: isLoading
                  ? SizedBox(
                      width: Sizes.size_20,
                      height: Sizes.size_20,
                      child: CircularProgressIndicator(
                        strokeWidth: Sizes.size_2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Icon(
                      widget.orderId != null
                          ? Icons.save
                          : Icons.shopping_cart_checkout,
                      color: Colors.white,
                    ),
              label: Text(
                isLoading
                    ? 'processing'.tr()
                    : (widget.orderId != null
                        ? 'confirmEdits'.tr()
                        : 'confirmSale'.tr()),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _canSubmit() {
    if (isLoading) return false;

    // Check if order has content
    final hasContent = widget.provider.hasProducts
        ? widget.provider.selectedProducts.isNotEmpty
        : widget.provider.totalController.text.isNotEmpty;

    if (!hasContent) return false;

    // Check payment state requirements for contact selection
    if ((paymentType == PaymentState.partiallyPaid ||
            paymentType == PaymentState.notPaid) &&
        widget.provider.selectedContact == null) {
      return false;
    }

    return true;
  }

  Future<void> _handleConfirmation() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      if (widget.orderId != null) {
        // Edit existing order
        await widget.provider.editOrder(context, widget.orderId);
      } else {
        // Create new order
        await widget.provider.addPayment(
          context: context,
          paymentState: paymentType,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
}
