import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/desktop/order_action_section.dart';
import 'confirm_bottom_sheet/widgets/sheet_handle.dart';
import 'confirm_bottom_sheet/widgets/sheet_header.dart';
import 'confirm_bottom_sheet/widgets/error_display.dart';
import 'confirm_bottom_sheet/widgets/payment_summary_cards.dart';
import 'confirm_bottom_sheet/widgets/contact_section.dart';
import 'confirm_bottom_sheet/widgets/credit_usage_notification.dart';
import 'confirm_bottom_sheet/widgets/payment_options_section.dart';
import 'confirm_bottom_sheet/widgets/partial_payment_input.dart';
import 'confirm_bottom_sheet/widgets/contact_warning.dart';
import 'confirm_bottom_sheet/widgets/action_buttons_section.dart';
import 'confirm_bottom_sheet/utils/confirm_sheet_styles.dart';
import 'confirm_bottom_sheet/utils/confirm_sheet_utils.dart';
import 'confirm_bottom_sheet/types/confirm_sheet_types.dart';

/// Enhanced confirm bottom sheet with modular components
///
/// Provides a comprehensive payment confirmation interface with
/// proper localization, theming, and component separation
class ConfirmBottomSheet extends StatefulWidget {
  /// Localization key for the title
  final String titleKey;

  /// Localization key for confirm button text
  final String confirmButtonTextKey;

  /// Callback when confirmation is pressed
  final Future<void>? onConfirm;

  /// Total amount for the transaction
  final num totalAmount;

  /// Payment provider containing transaction data
  final BasePaymentProvider provider;

  /// Whether to show contact selection section
  final bool showContactSection;

  /// Type of contact to add when creating new
  final ContactType? contactTypeToAdd;

  const ConfirmBottomSheet({
    super.key,
    required this.titleKey,
    required this.confirmButtonTextKey,
    this.onConfirm,
    required this.totalAmount,
    required this.provider,
    this.showContactSection = true,
    this.contactTypeToAdd,
  });

  @override
  State<ConfirmBottomSheet> createState() => _ConfirmBottomSheetState();
}

class _ConfirmBottomSheetState extends State<ConfirmBottomSheet> {
  PaymentState paymentType = PaymentState.fullyPaid;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final compactLayout = ConfirmSheetUtils.isCompactLayout(context);

    return Padding(
      padding: ConfirmSheetUtils.getKeyboardAvoidancePadding(context),
      child: Container(
        constraints: ConfirmSheetUtils.getSheetConstraints(context),
        decoration: ConfirmSheetStyles.sheetDecoration(context),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_16,
              vertical:
                  compactLayout ? Sizes.paddingAll_8 : Sizes.paddingAll_16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sheet handle indicator
                SheetHandle(compactLayout: compactLayout),

                // Header with title and summary icon
                SheetHeader(
                  titleKey: widget.titleKey,
                  totalAmount: widget.totalAmount,
                  compactLayout: compactLayout,
                ),

                Divider(
                  height: compactLayout ? Sizes.height_16 : Sizes.height_20,
                ),

                // Error messages display
                if (ConfirmSheetUtils.hasValidationErrors(widget.provider))
                  ErrorDisplay(error: widget.provider.errorMessages!),

                // Payment summary cards
                PaymentSummaryCards(
                  provider: widget.provider,
                  compactLayout: compactLayout,
                ),

                // Customer information section
                if (widget.showContactSection)
                  ContactSection(
                    provider: widget.provider,
                    contactTypeToAdd: widget.contactTypeToAdd,
                    compactLayout: compactLayout,
                    onContactSelected: (_) => setState(() {}),
                  ),

                // Credit usage notification
                CreditUsageNotification(provider: widget.provider),

                // Payment options
                PaymentOptionsSection(
                  provider: widget.provider,
                  totalAmount: widget.totalAmount,
                  paymentType: paymentType,
                  onPaymentTypeChanged: (type) =>
                      setState(() => paymentType = type),
                  compactLayout: compactLayout,
                ),

                // Partial payment input fields
                PartialPaymentInput(
                  provider: widget.provider,
                  isPartialPayment: paymentType == PaymentState.partiallyPaid,
                  compactLayout: compactLayout,
                  onChanged: () => setState(() {}),
                ),

                // Contact warning for partial payment
                ContactWarning(
                  provider: widget.provider,
                  isPartialPayment: paymentType == PaymentState.partiallyPaid ||
                      paymentType == PaymentState.notPaid,
                  showContactSection: widget.showContactSection,
                ),
                if (widget.provider is SalesProvider)
                  OrderActionSection(
                    provider: widget.provider as SalesProvider,
                    compactLayout: compactLayout,
                    paymentState: paymentType,
                  )
                else
                  ActionButtonsSection(
                    provider: widget.provider,
                    onConfirm: _handleConfirm,
                    confirmButtonTextKey: widget.confirmButtonTextKey,
                    isLoading: isLoading,
                    isPartialPayment: paymentType == PaymentState.partiallyPaid,
                    showContactSection: widget.showContactSection,
                    compactLayout: compactLayout,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Handles confirmation action with proper state management
  Future<void> _handleConfirm() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      await widget.onConfirm;
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      // Error will be shown through the provider's error state
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
}
