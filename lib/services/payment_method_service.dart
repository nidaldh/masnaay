import 'package:flutter/foundation.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/services/mixin/api_error_handler_mixin.dart';
import 'package:mahaly/utils/api_client.dart';

class PaymentMethodService with ApiErrorHandlerMixin {
  static const String _baseUri = '/api/v1/payment-methods';

  /// Get all available payment methods for current store
  static Future<({List<PaymentMethodModel>? data, FailedResponseModel? error})>
      getAvailablePaymentMethods({bool includeInactive = false}) async {
    try {
      final response = await ApiClient.get(
        includeInactive ? '$_baseUri?include_inactive=true' : _baseUri,
        isAuth: true,
      );

      if (response.statusCode == 200) {
        final List<dynamic> paymentMethodsList = response.data is List
            ? response.data
            : (response.data['payment_methods'] ?? []);
        final paymentMethods = paymentMethodsList
            .map((json) => PaymentMethodModel.fromJson(json))
            .toList();
        return (data: paymentMethods, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message:
            "Failed to load payment methods: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e, s) {
      debugPrint('Error in getAvailablePaymentMethods: ${e.toString()}');
      debugPrint(s.toString());

      final instance = PaymentMethodService();
      final failedResponse = instance.handleApiError(
        e,
        'Failed to load payment methods',
        notFoundMessage: 'Payment methods not found',
        serverErrorMessage: 'Server error while loading payment methods',
        networkErrorMessage: 'Network error while loading payment methods',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Get specific payment method by ID
  static Future<({PaymentMethodModel? data, FailedResponseModel? error})>
      getById(int id) async {
    try {
      final response = await ApiClient.get(
        '$_baseUri/$id',
        isAuth: true,
      );

      if (response.statusCode == 200 &&
          response.data['payment_method'] != null) {
        final paymentMethod =
            PaymentMethodModel.fromJson(response.data['payment_method']);
        return (data: paymentMethod, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message:
            "Failed to load payment method: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in getById: ${e.toString()}');

      final instance = PaymentMethodService();
      final failedResponse = instance.handleApiError(
        e,
        'Failed to load payment method',
        notFoundMessage: 'Payment method not found',
        serverErrorMessage: 'Server error while loading payment method',
        networkErrorMessage: 'Network error while loading payment method',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Create custom payment method
  static Future<({PaymentMethodModel? data, FailedResponseModel? error})>
      create({
    required String name,
    required bool requiresReference,
    bool isActive = true,
  }) async {
    try {
      final data = {
        'name': name,
        'requires_reference': requiresReference,
        'is_active': isActive,
      };

      final response = await ApiClient.post(
        _baseUri,
        data,
        isAuth: true,
      );

      if (response.statusCode == 201 &&
          response.data['payment_method'] != null) {
        final paymentMethod =
            PaymentMethodModel.fromJson(response.data['payment_method']);
        return (data: paymentMethod, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message:
            "Failed to create payment method: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in create: ${e.toString()}');

      final instance = PaymentMethodService();
      final failedResponse = instance.handleApiError(
        e,
        'Failed to create payment method',
        notFoundMessage: 'Payment method creation failed',
        serverErrorMessage: 'Server error while creating payment method',
        networkErrorMessage: 'Network error while creating payment method',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Update custom payment method
  static Future<({PaymentMethodModel? data, FailedResponseModel? error})>
      update(
    int id, {
    String? name,
    bool? requiresReference,
    bool? isActive,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (requiresReference != null) {
        data['requires_reference'] = requiresReference;
      }
      if (isActive != null) data['is_active'] = isActive;

      final response = await ApiClient.put(
        '$_baseUri/$id',
        data,
        isAuth: true,
      );

      if (response.statusCode == 200 &&
          response.data['payment_method'] != null) {
        final paymentMethod =
            PaymentMethodModel.fromJson(response.data['payment_method']);
        return (data: paymentMethod, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message:
            "Failed to update payment method: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in update: ${e.toString()}');

      final instance = PaymentMethodService();
      final failedResponse = instance.handleApiError(
        e,
        'Failed to update payment method',
        notFoundMessage: 'Payment method update failed',
        serverErrorMessage: 'Server error while updating payment method',
        networkErrorMessage: 'Network error while updating payment method',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Delete custom payment method
  static Future<({bool? data, FailedResponseModel? error})> delete(
      int id) async {
    try {
      final response = await ApiClient.delete(
        '$_baseUri/$id',
        isAuth: true,
      );

      if (response.statusCode == 200) {
        return (data: true, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message:
            "Failed to delete payment method: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in delete: ${e.toString()}');

      final instance = PaymentMethodService();
      final failedResponse = instance.handleApiError(
        e,
        'Failed to delete payment method',
        notFoundMessage: 'Payment method deletion failed',
        serverErrorMessage: 'Server error while deleting payment method',
        networkErrorMessage: 'Network error while deleting payment method',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Helper: Get Cash method from list
  static PaymentMethodModel? getCashMethod(List<PaymentMethodModel> methods) {
    try {
      return methods.firstWhere((m) => m.isCash());
    } catch (e) {
      return null;
    }
  }

  /// Helper: Get Checks method from list
  static PaymentMethodModel? getChecksMethod(List<PaymentMethodModel> methods) {
    try {
      return methods.firstWhere((m) => m.isChecks());
    } catch (e) {
      return null;
    }
  }
}
