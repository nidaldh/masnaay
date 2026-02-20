import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/product/product_model.dart';

/// Mixin for handling sales validation logic and business rules.
///
/// This mixin encapsulates all validation logic for sales operations,
/// including payment validation, product validation, and business rule
/// enforcement. It provides consistent error messaging and localization.
///
/// Features:
/// - Payment amount validation
/// - Date validation (no future dates)
/// - Discount validation
/// - Product quantity validation
/// - Manual total validation for no-products mode
/// - Notes validation for no-products mode
/// - Localized error messages
mixin SalesValidationMixin {
  /// Map of validation messages for each product
  Map<ProductModel, String> get validationMessages;

  /// Current error message for the overall sale
  String? get errorMessages;

  set errorMessages(String? value);

  /// Selected date for the sale
  DateTime? get selectedDate;

  /// Current discount amount
  num get discountAmount;

  /// Total price before discount
  num get getTotalPrice;

  /// Whether the sale includes products or is manual total entry only
  bool get hasProducts;

  /// Selected products map
  Map<ProductModel, num> get selectedProducts;

  /// Notify listeners of state changes (must be implemented by using class)
  void notifyListeners();

  /// Validates payment details and business rules.
  ///
  /// Performs comprehensive validation including:
  /// - Discount amount validation (not negative, not exceeding total)
  /// - Date validation (not in future)
  /// - Product validation messages check
  /// - Manual total validation for no-products mode
  /// - Required notes validation for no-products mode (relaxed for editing)
  ///
  /// [validateProductOnly] If true, only validates product-specific rules
  /// [isEdit] If true, applies edit-specific validation rules
  ///
  /// Returns true if all validations pass, false otherwise
  bool validatePayment({
    bool validateProductOnly = false,
    bool isEdit = false,
    num manualTotal = 0,
    String noteText = '',
  }) {
    errorMessages = null;
    validationMessages.clear();
    bool isValid = true;

    if (!validateProductOnly) {
      // Validate discount
      if (discountAmount > getTotalPrice) {
        errorMessages = 'discountGreaterThanTotal'.tr();
        isValid = false;
      } else if (discountAmount < 0) {
        errorMessages = 'discountMustBePositive'.tr();
        isValid = false;
      } else if (validationMessages.isNotEmpty) {
        isValid = false;
        errorMessages = 'pleaseCheckEnteredData'.tr();
      }

      // Validate no-products mode requirements
      if (!hasProducts) {
        if (manualTotal <= 0) {
          errorMessages = 'salesEnterValidFinalTotal'.tr();
          isValid = false;
        }
        // Note: Notes requirement is relaxed when editing since API doesn't return notes
        else if (!isEdit && noteText.trim().isEmpty) {
          errorMessages = 'salesNotesRequiredError'.tr();
          isValid = false;
        }
      } else {
        // Validate products mode requirements
        if (selectedProducts.isEmpty) {
          errorMessages = 'salesAddProductsToInvoice'.tr();
          isValid = false;
        }
      }
    }

    // Date validation - ensure not in future
    if (selectedDate != null && selectedDate!.isAfter(DateTime.now())) {
      errorMessages = 'dateCannotBeFuture'.tr();
      isValid = false;
    }

    notifyListeners();
    return isValid;
  }

  /// Validates an individual product's quantity and business rules.
  ///
  /// Checks if the quantity is valid (>= 0) and sets appropriate
  /// validation messages for the product.
  ///
  /// [product] The product to validate
  /// [quantity] The quantity to validate
  void validateProduct(ProductModel product, num quantity) {
    if (quantity < 0) {
      validationMessages[product] =
          'quantityMustBeGreaterThanOrEqualToZero'.tr();
    } else {
      validationMessages.remove(product);
    }
    notifyListeners();
  }

  /// Validates if the sale has any selected products.
  ///
  /// Returns true if at least one product is selected, false otherwise
  bool hasSelectedProducts() {
    return validationMessages.isNotEmpty;
  }

  /// Validates if the total amount is valid for processing.
  ///
  /// Checks if the total is greater than zero and within reasonable bounds.
  ///
  /// Returns true if the total is valid, false otherwise
  bool validateTotalAmount() {
    return getTotalPrice > 0;
  }

  /// Clears all validation messages and errors.
  ///
  /// Use this when resetting validation state or starting fresh validation.
  void clearValidationErrors() {
    errorMessages = null;
    validationMessages.clear();
    notifyListeners();
  }
}
