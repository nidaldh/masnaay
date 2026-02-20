import 'package:flutter/material.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:dio/dio.dart';
import 'package:mahaly/models/response/failed_response_model.dart';

/// Centralized error handling for contact operations
class ContactErrorHandler {
  /// Handle API errors with optional context for user feedback
  static void handleApiError(
    dynamic error, {
    BuildContext? context,
    String? customMessage,
    StackTrace? stackTrace,
  }) {
    String errorMessage = customMessage ?? 'An unexpected error occurred';

    if (error is DioException && error.response?.data != null) {
      try {
        final failedResponse =
            FailedResponseModel.fromJson(error.response!.data);
        errorMessage = failedResponse.message ?? errorMessage;
      } catch (e) {
        errorMessage = error.response?.data.toString() ?? errorMessage;
      }
    } else if (error is Exception) {
      errorMessage = error.toString();
    }

    // Log the error
    ApiClient.logError(error, stackTrace ?? StackTrace.current);

    // Show user feedback if context is available
    if (context != null) {
      errorSnackBar(context, errorMessage);
    }
  }

  /// Handle API errors and return FailedResponseModel for operations that need it
  static FailedResponseModel? handleApiErrorWithResult(
    dynamic error, {
    BuildContext? context,
    String? customMessage,
    StackTrace? stackTrace,
  }) {
    if (error is DioException && error.response?.data != null) {
      try {
        final failedResponse =
            FailedResponseModel.fromJson(error.response!.data);

        // Show user feedback if context is available
        if (context != null) {
          errorSnackBar(context,
              failedResponse.message ?? customMessage ?? 'Operation failed');
        }

        return failedResponse;
      } catch (e) {
        // Fallback error handling
        handleApiError(error,
            context: context,
            customMessage: customMessage,
            stackTrace: stackTrace);
        return FailedResponseModel(
          message: customMessage ?? 'Operation failed',
          errors: {
            'general': [error.toString()]
          },
        );
      }
    }

    // Handle non-Dio exceptions
    handleApiError(error,
        context: context, customMessage: customMessage, stackTrace: stackTrace);
    return FailedResponseModel(
      message: customMessage ?? 'Operation failed',
      errors: {
        'general': [error.toString()]
      },
    );
  }
}
