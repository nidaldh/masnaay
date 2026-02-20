import 'package:flutter/material.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';

/// Utility functions and calculations for ConfirmBottomSheet components
///
/// Provides centralized business logic and helper methods
class ConfirmSheetUtils {
  /// Determines if the layout should be compact based on screen height
  static bool isCompactLayout(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return screenHeight < 700;
  }

  /// Calculates the maximum height constraint for the bottom sheet
  static double calculateMaxHeight(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return screenHeight * 0.85;
  }

  /// Determines if payment options should be shown
  /// Hides payment options if contact credit equals or exceeds total amount
  static bool shouldShowPaymentOptions(
      BasePaymentProvider provider, num totalAmount) {
    return provider.contactCredit < totalAmount;
  }

  /// Checks if the confirm button should be disabled
  static bool isConfirmButtonDisabled({
    required bool isLoading,
    required bool isFullyPaid,
    required bool showContactSection,
    required BasePaymentProvider provider,
  }) {
    return isLoading ||
        (!isFullyPaid &&
            showContactSection &&
            provider.selectedContact == null);
  }

  /// Formats currency amount using the app's number formatter
  static String formatAmount(num amount) {
    return numberFormatter.format(amount);
  }

  /// Returns the appropriate icon for remaining amount status
  static IconData getRemainingAmountIcon(num remainingAmount) {
    return remainingAmount < 0
        ? Icons.error_outline
        : Icons.check_circle_outline;
  }

  /// Returns the appropriate color for remaining amount status
  static Color getRemainingAmountColor(num remainingAmount) {
    return remainingAmount < 0 ? Colors.red : Colors.green;
  }

  /// Validates partial payment amount
  static String? validatePartialPaymentAmount(
    String? value,
    num totalAmount,
    num contactCredit,
  ) {
    if (value == null || value.isEmpty) {
      return 'paid_amount_required'; // Localization key
    }

    final amount = num.tryParse(value);
    if (amount == null || amount < 0) {
      return 'invalid_amount'; // Localization key
    }

    final maxAllowedAmount = totalAmount - contactCredit;
    if (amount > maxAllowedAmount) {
      return 'amount_exceeds_maximum'; // Localization key
    }

    return null;
  }

  /// Calculates the bottom padding including keyboard inset
  static double calculateBottomPadding(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return viewInsets > 0 ? viewInsets : 0;
  }

  /// Formats credit usage message with amount
  static String formatCreditUsageMessage(num creditAmount) {
    return formatAmount(creditAmount);
  }

  /// Determines if contact section should be expanded by default
  static bool shouldExpandContactSection(bool compactLayout) {
    return !compactLayout;
  }

  /// Returns the appropriate payment state based on selection
  static String getPaymentStateKey(bool isFullyPaid) {
    return isFullyPaid ? 'fullyPaid' : 'partiallyPaid';
  }

  /// Calculates the required payment amount after credit
  static num calculateRequiredAmount(num totalAmount, num contactCredit) {
    return (totalAmount - contactCredit).clamp(0, totalAmount);
  }

  /// Checks if there are validation errors in the provider
  static bool hasValidationErrors(BasePaymentProvider provider) {
    return provider.errorMessages != null && provider.errorMessages!.isNotEmpty;
  }

  /// Returns appropriate container constraints for responsive design
  static BoxConstraints getSheetConstraints(BuildContext context) {
    return BoxConstraints(
      maxHeight: calculateMaxHeight(context),
    );
  }

  /// Determines the appropriate EdgeInsets for sheet content
  static EdgeInsets getSheetPadding(bool compactLayout) {
    return EdgeInsets.symmetric(
      horizontal:
          16.0, // Using fixed value, will be replaced with Sizes in components
      vertical: compactLayout ? 8.0 : 16.0,
    );
  }

  /// Returns the bottom inset padding for keyboard avoidance
  static EdgeInsets getKeyboardAvoidancePadding(BuildContext context) {
    return EdgeInsets.only(
      bottom: MediaQuery.of(context).viewInsets.bottom,
    );
  }
}
