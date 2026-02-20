import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:dio/dio.dart';
import 'package:mahaly/models/response/failed_response_model.dart';

mixin ApiErrorHandlerMixin {
  /// Handle API errors and extract field-specific validation errors
  ///
  /// [error] - The error object (usually DioException)
  /// [fallbackMessage] - Default error message if no specific error is found
  /// [fieldMapping] - Optional mapping from API field names to form field names
  /// [notFoundMessage] - Custom message for 404 errors
  /// [serverErrorMessage] - Custom message for 500 errors
  /// [networkErrorMessage] - Custom message for network errors
  FailedResponseModel handleApiError(
    dynamic error,
    String fallbackMessage, {
    String? notFoundMessage,
    String? serverErrorMessage,
    String? networkErrorMessage,
  }) {
    Map<String, dynamic> fieldErrors = {};
    String errorMessage = fallbackMessage;

    if (error is DioException) {
      if (error.response?.statusCode == 422) {
        // Validation error - extract field-specific errors
        final responseData = error.response?.data;
        if (responseData is Map<String, dynamic>) {
          // Extract general message
          if (responseData['message'] != null) {
            errorMessage = responseData['message'];
          }

          // Extract field-specific errors
          if (responseData['errors'] is Map<String, dynamic>) {
            fieldErrors = responseData['errors'] as Map<String, dynamic>;
          }
        }
      } else if (error.response?.statusCode == 404) {
        errorMessage = notFoundMessage ?? 'resource_not_found'.tr();
      } else if (error.response?.statusCode == 500) {
        errorMessage = error.response?.data?['message'] ??
            (serverErrorMessage ?? 'server_error'.tr());
      } else {
        // Other HTTP errors
        errorMessage = error.response?.data?['message'] ?? errorMessage;
      }
    } else {
      // Network or other errors
      errorMessage = fallbackMessage;
    }

    // Set error message if the mixin is used with a provider that has _setError method
    _setErrorIfAvailable(errorMessage);

    return FailedResponseModel(
      success: false,
      message: errorMessage,
      errors: fieldErrors,
    );
  }

  /// Overloaded method for backward compatibility with existing code
  /// This method matches the original signature used in some providers
  void handleApiErrorSimple(dynamic error, String fallbackMessage) {
    handleApiError(
      error,
      fallbackMessage,
      notFoundMessage: customNotFoundMessage,
      serverErrorMessage: customServerErrorMessage,
      networkErrorMessage: customNetworkErrorMessage,
    );
  }

  /// Try to set error message if the provider has a _setError method
  void _setErrorIfAvailable(String errorMessage) {
    try {
      // Use reflection to check if the class has a _setError method
      // This is a fallback approach - providers should implement _setError
      final setErrorMethod = (this as dynamic)._setError;
      if (setErrorMethod != null && setErrorMethod is Function) {
        setErrorMethod(errorMessage);
      }
    } catch (e) {
      // If _setError is not available, just log the error
      debugPrint('Error setting error message: $e');
    }
  }

  /// Get default field mapping for subscription types
  /// This can be overridden by providers that need custom field mappings
  Map<String, String> get defaultFieldMapping => {};

  /// Get custom error messages for specific status codes
  /// This can be overridden by providers that need custom error messages
  String? get customNotFoundMessage => null;

  String? get customServerErrorMessage => null;

  String? get customNetworkErrorMessage => null;
}
