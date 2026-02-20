/// Enums and type definitions for ConfirmBottomSheet components
///
/// Provides type safety and consistency across the confirm sheet system
library;

/// Represents the different payment states available
enum PaymentState {
  /// Payment for the full amount
  fullyPaid,

  /// Partial payment with remaining amount to be credited
  partiallyPaid,

  /// No payment - amount will be credited to customer account
  notPaid,
}

/// Represents the different types of confirmation sheets
enum ConfirmSheetType {
  /// Sales confirmation sheet
  sales,

  /// Purchase confirmation sheet
  purchase,

  /// Payment confirmation sheet
  payment,

  /// General confirmation sheet
  general,
}

/// Represents the current state of the confirmation process
enum ConfirmationState {
  /// Initial state, ready for user input
  ready,

  /// Processing the confirmation action
  processing,

  /// Confirmation completed successfully
  completed,

  /// Confirmation failed with error
  error,
}

/// Represents different validation states
enum ValidationState {
  /// Valid input, no errors
  valid,

  /// Invalid input with specific error
  invalid,

  /// Warning state (not blocking but needs attention)
  warning,

  /// No validation performed yet
  unknown,
}

/// Type definition for payment state change callbacks
typedef PaymentTypeCallback = void Function(PaymentState paymentType);

/// Type definition for confirmation action callbacks
typedef ConfirmationCallback = Future<void> Function();

/// Type definition for validation callbacks
typedef ValidationCallback = String? Function(String? value);

/// Type definition for amount formatting callbacks
typedef AmountFormatter = String Function(num amount);

/// Extension methods for PaymentType enum
extension PaymentTypeExtension on PaymentState {
  /// Returns the localization key for the payment type
  String get localizationKey {
    switch (this) {
      case PaymentState.fullyPaid:
        return 'payFullAmount';
      case PaymentState.partiallyPaid:
        return 'partialPayment';
      case PaymentState.notPaid:
        return 'notPaidOption';
    }
  }

  /// Returns true if this payment type requires amount input
  bool get requiresAmountInput {
    switch (this) {
      case PaymentState.fullyPaid:
        return false;
      case PaymentState.partiallyPaid:
        return true;
      case PaymentState.notPaid:
        return false;
    }
  }

  /// Returns true if this payment type requires contact selection
  bool get requiresContact {
    switch (this) {
      case PaymentState.fullyPaid:
        return false;
      case PaymentState.partiallyPaid:
        return true;
      case PaymentState.notPaid:
        return true;
    }
  }
}

/// Extension methods for ConfirmationState enum
extension ConfirmationStateExtension on ConfirmationState {
  /// Returns true if the state allows user interaction
  bool get allowsInteraction {
    switch (this) {
      case ConfirmationState.ready:
        return true;
      case ConfirmationState.processing:
        return false;
      case ConfirmationState.completed:
        return false;
      case ConfirmationState.error:
        return true;
    }
  }

  /// Returns true if loading indicator should be shown
  bool get showsLoading {
    return this == ConfirmationState.processing;
  }
}

/// Extension methods for ValidationState enum
extension ValidationStateExtension on ValidationState {
  /// Returns true if the validation state blocks progression
  bool get isBlocking {
    return this == ValidationState.invalid;
  }

  /// Returns true if the validation state shows a warning
  bool get showsWarning {
    return this == ValidationState.warning;
  }
}
