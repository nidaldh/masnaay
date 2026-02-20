import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';

/// Utility class for handling errors in sales operations.
///
/// This class provides centralized error handling for sales operations,
/// including API errors, validation errors, and user feedback mechanisms.
/// It ensures consistent error messaging and localization across the app.
///
/// Features:
/// - API error parsing and handling
/// - Product validation error processing
/// - Localized error messages
/// - User-friendly error feedback
/// - Consistent error logging
class SalesErrorHandlers {
  /// Handles errors that occur during sale operations.
  ///
  /// Provides consistent error handling for both online and offline operations:
  /// - Parses DioException responses for API errors
  /// - Handles product validation errors specially
  /// - Shows localized error messages to users
  /// - Logs unexpected errors for debugging
  ///
  /// [e] The exception that occurred
  /// [s] Stack trace for debugging
  /// [context] Build context for showing error messages
  /// [selectedProducts] Map of selected products for validation error mapping
  /// [validationMessages] Map to store product-specific validation messages
  /// [setErrorMessage] Function to set the global error message
  static void handleSaleError({
    required dynamic e,
    required StackTrace s,
    required BuildContext context,
    required Map<ProductModel, num> selectedProducts,
    required Map<ProductModel, String> validationMessages,
    required Function(String?) setErrorMessage,
  }) {
    if (e is DioException && e.response != null) {
      final errorResponse = FailedResponseModel.fromJson(e.response!.data);
      handleProductValidationErrors(
        errorResponse: errorResponse,
        selectedProducts: selectedProducts,
        validationMessages: validationMessages,
        setErrorMessage: setErrorMessage,
      );
      errorSnackBar(context, errorResponse.message ?? 'errorOccurred'.tr());
    } else {
      ApiClient.logError(e, s);
      errorSnackBar(context, 'unexpectedError'.tr());
    }
  }

  /// Handles errors specific to order editing operations.
  ///
  /// Processes API responses for order editing failures and shows
  /// appropriate error messages to the user.
  ///
  /// [response] The API response containing error information
  /// [context] Build context for showing error messages
  /// [selectedProducts] Map of selected products for validation error mapping
  /// [validationMessages] Map to store product-specific validation messages
  /// [setErrorMessage] Function to set the global error message
  static void handleEditOrderError({
    required dynamic response,
    required BuildContext context,
    required Map<ProductModel, num> selectedProducts,
    required Map<ProductModel, String> validationMessages,
    required Function(String?) setErrorMessage,
  }) {
    final errorResponse = FailedResponseModel.fromJson(response.data);
    handleProductValidationErrors(
      errorResponse: errorResponse,
      selectedProducts: selectedProducts,
      validationMessages: validationMessages,
      setErrorMessage: setErrorMessage,
    );
    errorSnackBar(context, errorResponse.message ?? 'orderUpdateFailed'.tr());
  }

  /// Handles product-specific validation errors from API responses.
  ///
  /// Parses product validation errors and associates them with specific
  /// products in the UI for targeted error display.
  ///
  /// [errorResponse] The parsed error response from the API
  /// [selectedProducts] Map of selected products for validation error mapping
  /// [validationMessages] Map to store product-specific validation messages
  /// [setErrorMessage] Function to set the global error message
  static void handleProductValidationErrors({
    required FailedResponseModel errorResponse,
    required Map<ProductModel, num> selectedProducts,
    required Map<ProductModel, String> validationMessages,
    required Function(String?) setErrorMessage,
  }) {
    if (errorResponse.errors.containsKey('products')) {
      final productErrors = errorResponse.errors['products'];

      if (productErrors.isEmpty) {
        setErrorMessage(errorResponse.message ?? 'errorOccurred'.tr());
      } else if (productErrors is String) {
        setErrorMessage(productErrors);
      } else {
        // Handle individual product errors
        productErrors.forEach((productId, errorMessage) {
          try {
            final product = selectedProducts.keys
                .firstWhere((product) => product.id == productId);
            validationMessages[product] = errorMessage;
          } catch (e) {
            // Product not found in selection, set general error
            setErrorMessage(errorMessage);
          }
        });
      }
    }
  }

  /// Handles network connectivity errors.
  ///
  /// Provides user-friendly messages for network-related issues and
  /// suggests appropriate actions (retry, check connection, etc.).
  ///
  /// [context] Build context for showing error messages
  /// [isOfflineSupported] Whether offline mode is available for fallback
  static void handleNetworkError({
    required BuildContext context,
    bool isOfflineSupported = false,
  }) {
    String message = 'networkError'.tr();
    if (isOfflineSupported) {
      message = 'networkErrorOfflineAvailable'.tr();
    }
    errorSnackBar(context, message);
  }

  /// Handles validation errors for business rules.
  ///
  /// Shows specific error messages for various business rule violations
  /// like invalid quantities, pricing issues, or date restrictions.
  ///
  /// [context] Build context for showing error messages
  /// [validationError] The specific validation error that occurred
  static void handleValidationError({
    required BuildContext context,
    required String validationError,
  }) {
    errorSnackBar(context, validationError);
  }

  /// Handles timeout errors during API operations.
  ///
  /// Provides appropriate messaging for timeout situations and suggests
  /// retry actions or offline alternatives.
  ///
  /// [context] Build context for showing error messages
  /// [operation] The operation that timed out (for specific messaging)
  static void handleTimeoutError({
    required BuildContext context,
    required String operation,
  }) {
    final message = 'operationTimeout'.tr(namedArgs: {'operation': operation});
    errorSnackBar(context, message);
  }

  /// Handles authentication/authorization errors.
  ///
  /// Shows appropriate messages for auth-related errors and may trigger
  /// navigation to login screen if necessary.
  ///
  /// [context] Build context for showing error messages
  /// [shouldNavigateToLogin] Whether to redirect to login screen
  static void handleAuthError({
    required BuildContext context,
    bool shouldNavigateToLogin = false,
  }) {
    errorSnackBar(context, 'authError'.tr());
    if (shouldNavigateToLogin) {
      // Handle navigation to login if needed
      // This could be implemented based on app's navigation pattern
    }
  }

  /// Handles server errors (5xx status codes).
  ///
  /// Provides user-friendly messaging for server-side issues and
  /// suggests appropriate user actions.
  ///
  /// [context] Build context for showing error messages
  /// [statusCode] The HTTP status code (optional)
  static void handleServerError({
    required BuildContext context,
    int? statusCode,
  }) {
    String message = 'serverError'.tr();
    if (statusCode != null) {
      message = 'server_error_with_code'
          .tr(namedArgs: {'code': statusCode.toString()});
    }
    errorSnackBar(context, message);
  }

  /// Shows a success message for completed operations.
  ///
  /// Provides consistent success messaging across the application.
  ///
  /// [context] Build context for showing success messages
  /// [message] The localized success message to display
  static void showSuccessMessage({
    required BuildContext context,
    required String message,
  }) {
    successSnackBar(context, message);
  }

  /// Shows an info message for user notifications.
  ///
  /// Provides consistent info messaging across the application.
  ///
  /// [context] Build context for showing info messages
  /// [message] The localized info message to display
  static void showInfoMessage({
    required BuildContext context,
    required String message,
  }) {
    // Using success snackbar for info messages as there's no specific info method
    successSnackBar(context, message);
  }
}
