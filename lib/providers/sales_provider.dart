import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/mixins/sales_product_mixin.dart';
import 'package:mahaly/providers/mixins/sales_validation_mixin.dart';
import 'package:mahaly/providers/helpers/sales_api_helpers.dart';
import 'package:mahaly/providers/helpers/sales_error_handlers.dart';
import 'package:mahaly/services/payment_method_service.dart';

/// Enhanced SalesProvider with improved architecture and separated concerns.
///
/// This provider manages the complete sales workflow including product selection,
/// payment processing, validation, and both online/offline order creation.
/// It follows a clean architecture pattern with separated concerns using mixins
/// and helper classes.
///
/// Architecture:
/// - Product management via [SalesProductMixin]
/// - Validation logic via [SalesValidationMixin]
/// - API operations via [SalesApiHelpers]
/// - Error handling via [SalesErrorHandlers]
///
/// Key Features:
/// - Clean separation of concerns
/// - Comprehensive validation and error handling
/// - Online/offline order processing
/// - Localized error messages and user feedback
/// - Memory-efficient state management
/// - Extensive documentation and maintainability
/// - Support for both product-based and manual total orders
///
/// Usage:
/// ```dart
/// final salesProvider = Provider.of<SalesProvider>(context);
/// salesProvider.addProduct(product);
/// salesProvider.setCustomPrice(product, newPrice);
/// await salesProvider.addPayment(context: context);
/// ```
class SalesProvider extends BasePaymentProvider
    with SalesProductMixin, SalesValidationMixin {
  bool _disposed = false;
  // Core state management
  @override
  Map<ProductModel, num> selectedProducts = <ProductModel, num>{};
  @override
  Map<ProductModel, num> customPrices = <ProductModel, num>{};
  @override
  Map<ProductModel, String> validationMessages = <ProductModel, String>{};

  /// Whether the discount field is currently visible in the UI
  bool showDiscountField = false;

  /// Whether the sale includes products or is manual total entry only
  @override
  bool hasProducts = true;

  /// List of available products for selection
  List<ProductModel> products = [];

  /// Selected date for the sale (defaults to current date)
  @override
  DateTime? selectedDate = DateTime.now();

  // UI Controllers
  /// Controller for the product search field
  final TextEditingController searchController = TextEditingController();

  /// Controller for the discount amount input
  final TextEditingController discountAmountController =
      TextEditingController();

  /// Controller for manual total entry when hasProducts is false
  final TextEditingController totalController = TextEditingController();

  // Helper services
  final SalesApiHelpers _apiHelpers = SalesApiHelpers();

  // Computed properties for BasePaymentProvider
  num get unpaidAmount => netTotalPrice;

  @override
  num get newBalance => netTotalPrice;

  @override
  num get contactCredit {
    if (selectedContact == null) return 0;
    final creditAmount = selectedContact!.creditAmount;
    return unpaidAmount < creditAmount ? unpaidAmount : creditAmount;
  }

  @override
  num get paymentTotal {
    // Total from payment methods
    num total = getPaymentMethodsTotal;

    // Ensure checks total is included if method not in map
    final checksMethod =
        PaymentMethodService.getChecksMethod(availablePaymentMethods);
    if (checksMethod != null &&
        !paymentMethodAmounts.containsKey(checksMethod.id)) {
      total += getChecksTotal;
    }
    return total;
  }

  /// Amount remaining to be paid after payment methods and credit
  num get remainingAmount => requiredAmount - paymentTotal;

  /// Amount that MUST be paid by payment methods
  @override
  num get requiredAmount => netTotalPrice - contactCredit;

  /// Automatically derive the payment state based on entered amounts
  PaymentState get derivedPaymentState {
    if (paymentTotal <= 0) return PaymentState.notPaid;
    if (remainingAmount <= 0.01) return PaymentState.fullyPaid;
    return PaymentState.partiallyPaid;
  }

  /// Gets the current discount amount from the controller
  @override
  num get discountAmount {
    return discountAmountController.text.isNotEmpty
        ? double.tryParse(discountAmountController.text) ?? 0
        : 0;
  }

  /// Gets the total price using the mixin's calculation method or manual entry
  @override
  double get getTotalPrice {
    if (!hasProducts) {
      return NumExt.fromString(totalController.text).toDouble();
    }
    return calculateTotalPrice();
  }

  /// Gets the net total after applying discount
  num get netTotalPrice => getTotalPrice - discountAmount;

  // Public API methods

  /// Toggles between product-based and manual total entry modes.
  ///
  /// When switching to manual mode (hasProducts = false), clears all selected
  /// products and their associated data.
  ///
  /// [value] The new value for the toggle (inverted to match UI expectations)
  void toggleHasProducts(bool value) {
    hasProducts = !value;
    if (!hasProducts) {
      selectedProducts.clear();
      customPrices.clear();
      validationMessages.clear();
    }
    if (!_disposed) notifyListeners();
  }

  /// Initializes the provider with a list of available products.
  ///
  /// This should be called when the sales screen is first loaded
  /// to populate the available products for selection.
  ///
  /// [initialProducts] List of products available for sale
  void initializeProducts(List<ProductModel> initialProducts) {
    products = initialProducts;
    if (!_disposed) notifyListeners();
  }

  /// Toggles the visibility of the discount input field.
  ///
  /// This controls whether users can apply discounts to the sale.
  void toggleDiscountField() {
    showDiscountField = !showDiscountField;
    if (!_disposed) notifyListeners();
  }

  /// Sets the selected contact for this sale.
  ///
  /// The contact affects credit calculations and payment processing.
  ///
  /// [contact] The contact to associate with this sale (can be null)
  void setSelectedContact(ContactModel? contact) {
    if (selectedContact != contact) {
      selectedContact = contact;
      if (!_disposed) notifyListeners();
    }
  }

  /// Sets the date for this sale.
  ///
  /// [date] The date to set for the sale (cannot be in the future)
  void setSelectedDate(DateTime? date) {
    if (selectedDate != date) {
      selectedDate = date;
      if (!_disposed) notifyListeners();
    }
  }

  /// Handles changes to the cash amount input.
  ///
  /// This is called when the user modifies the cash payment amount
  /// to trigger necessary recalculations.
  void handleCashAmountChange() {
    if (!_disposed) notifyListeners();
  }

  /// Processes a sale with the specified payment state.
  ///
  /// This is the main method for creating sales orders. It handles:
  /// - Payment validation
  /// - Order data preparation
  /// - Online/offline processing logic
  /// - Error handling and user feedback
  ///
  /// [context] Build context for UI operations (snackbars, navigation)
  /// [paymentState] The payment state (fully paid, not paid, etc.)
  ///
  /// Returns true if the sale was successfully processed, false otherwise
  @override
  Future<bool> addPayment({
    required BuildContext context,
    PaymentState? paymentState,
  }) async {
    // For mobile compatibility: If no payment methods are explicitly added,
    // and a paymentState is provided, sync the cash amount before deriving final state.
    if (paymentMethodAmounts.isEmpty && paymentState != null) {
      final cashAmountStr = _apiHelpers.calculateCashAmountForPaymentState(
          paymentState, requiredAmount);
      if (cashAmountStr != null) {
        final cashAmount = num.tryParse(cashAmountStr) ?? 0;
        final cashMethod =
            PaymentMethodService.getCashMethod(availablePaymentMethods);
        if (cashMethod != null) {
          setPaymentMethodAmount(cashMethod.id, cashAmount);
        } else {
          cashAmountController.text = cashAmountStr;
        }
      }
    }

    final finalPaymentState = paymentState ?? derivedPaymentState;

    if (!validatePayment(
        manualTotal: num.tryParse(totalController.text) ?? 0,
        noteText: noteController.text)) {
      return false;
    }

    isLoading = true;
    if (!_disposed) notifyListeners();

    try {
      // Build order data
      final order = _apiHelpers.buildOrderData(
        selectedProducts: selectedProducts,
        customPrices: customPrices,
        netTotalPrice: netTotalPrice,
        discountAmount: discountAmount,
        selectedContact: selectedContact,
        paymentDetails: preparePaymentDetails(useCredit: true),
        noteText: noteController.text,
        paymentState: finalPaymentState,
        selectedDate: selectedDate,
        hasProducts: hasProducts,
      );

      // Process order online or offline
      if (_apiHelpers.shouldCreateSaleOnline()) {
        await _apiHelpers.createSaleOnline(order);
        if (context.mounted) {
          _resetSaleForm(context);
          SalesErrorHandlers.showSuccessMessage(
              context: context, message: 'orderAddedSuccessfully'.tr());
        }
        return true;
      } else {
        await _apiHelpers.createSaleOffline(order);
        if (context.mounted) {
          _resetSaleForm(context);
          SalesErrorHandlers.showSuccessMessage(
              context: context, message: 'orderAddedOffline'.tr());
        }
        return true;
      }
    } catch (e, s) {
      SalesErrorHandlers.handleSaleError(
        e: e,
        s: s,
        context: context,
        selectedProducts: selectedProducts,
        validationMessages: validationMessages,
        setErrorMessage: (String? message) => errorMessages = message,
      );
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
    return false;
  }

  /// Edits an existing order with updated product and pricing information.
  ///
  /// This method updates an existing order with current product selections
  /// and pricing. It only updates product-related information, not payment details.
  ///
  /// [context] Build context for UI operations
  /// [orderId] The ID of the order to edit
  ///
  /// Returns true if the order was successfully updated, false otherwise
  Future<bool> editOrder(BuildContext context, dynamic orderId) async {
    if (!validatePayment(
      isEdit: true,
      noteText: noteController.text,
      manualTotal: num.tryParse(totalController.text) ?? 0,
    )) {
      return false;
    }

    isLoading = true;
    if (!_disposed) notifyListeners();

    try {
      final order = _apiHelpers.buildEditOrderData(
        selectedProducts: selectedProducts,
        customPrices: customPrices,
        netTotalPrice: netTotalPrice,
        discountAmount: discountAmount,
        hasProducts: hasProducts,
        noteText: noteController.text,
      );

      final response = await ApiClient.put('/api/v1/orders/$orderId', order);

      if (response.statusCode == 200) {
        _resetSaleForm(context);
        SalesErrorHandlers.showSuccessMessage(
            context: context, message: 'order_updated_successfully'.tr());
        GoRouter.of(context).pop();
        return true;
      }

      SalesErrorHandlers.handleEditOrderError(
        response: response,
        context: context,
        selectedProducts: selectedProducts,
        validationMessages: validationMessages,
        setErrorMessage: (String? message) => errorMessages = message,
      );
      return false;
    } catch (e, s) {
      SalesErrorHandlers.handleSaleError(
        e: e,
        s: s,
        context: context,
        selectedProducts: selectedProducts,
        validationMessages: validationMessages,
        setErrorMessage: (String? message) => errorMessages = message,
      );
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
    return false;
  }

  /// Disposes of resources when the provider is no longer needed.
  ///
  /// This cleans up text controllers and calls the parent disposal method
  /// to prevent memory leaks.
  @override
  void dispose() {
    _disposed = true;
    searchController.dispose();
    discountAmountController.dispose();
    totalController.dispose();
    noteController.dispose();
    super.dispose();
  }

  /// Resets the sale form to its initial state.
  ///
  /// Clears all selections, form inputs, and state to prepare for a new sale.
  /// Also refreshes the product list to ensure current inventory data.
  ///
  /// [context] Build context for triggering product refresh
  void _resetSaleForm(BuildContext context) {
    clearProductSelection();
    discountAmountController.clear();
    totalController.clear();
    searchController.clear();
    clearPaymentState();
    hasProducts = true;
    selectedDate = null;
    context.read<ProductProvider>().fetchProducts();
  }
}
