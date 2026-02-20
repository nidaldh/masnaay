import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/services/mixin/api_error_handler_mixin.dart';
import 'package:mahaly/utils/api_client.dart';

class AuthService with ApiErrorHandlerMixin {
  static const String _baseUri = '/api/auth';

  static Future<({T? data, FailedResponseModel? error})> _handleApiCall<T>({
    required Future<T> Function() apiCall,
    required String operationName,
    String? notFoundMessage,
    String? serverErrorMessage,
    String? networkErrorMessage,
  }) async {
    try {
      final data = await apiCall();
      return (data: data, error: null);
    } catch (e, s) {
      debugPrint('Error in $operationName: ${e.toString()}');
      debugPrint('Error in $operationName: ${s.toString()}');

      final instance = AuthService();
      final failedResponse = instance.handleApiError(
        e,
        '${operationName.replaceAll(' ', '_')}_failed'.tr(),
        notFoundMessage: notFoundMessage,
        serverErrorMessage: serverErrorMessage,
        networkErrorMessage: networkErrorMessage,
      );

      return (data: null, error: failedResponse);
    }
  }

  static Future<({bool? data, FailedResponseModel? error})> register({
    required String mobileNumber,
    required String password,
    required String name,
  }) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.post(
          '$_baseUri/register',
          {
            'mobile_number': mobileNumber,
            'password': password,
            'name': name,
          },
          isAuth: true,
        );
        return true;
      },
      operationName: 'register',
      notFoundMessage: 'validation_failed'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  static Future<({SuccessResponseModel? data, FailedResponseModel? error})>
      login({
    required String mobileNumber,
    required String password,
  }) async {
    return _handleApiCall<SuccessResponseModel>(
      apiCall: () async {
        final response = await ApiClient.post(
          '$_baseUri/login',
          {
            'mobile_number': mobileNumber,
            'password': password,
          },
          isAuth: true,
        );
        return SuccessResponseModel.fromJson(response.data);
      },
      operationName: 'login',
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  static Future<({bool? data, FailedResponseModel? error})>
      sendResetPasswordOtp({
    required String mobileNumber,
  }) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.post(
          '$_baseUri/send-reset-password-otp',
          {
            'mobile_number': mobileNumber,
          },
          isAuth: true,
        );
        return true;
      },
      operationName: 'request otp',
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  static Future<({SuccessResponseModel? data, FailedResponseModel? error})>
      validateOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    return _handleApiCall<SuccessResponseModel>(
      apiCall: () async {
        final response = await ApiClient.post(
          '$_baseUri/validate-otp',
          {
            'mobile_number': mobileNumber,
            'otp': otp,
          },
          isAuth: true,
        );
        return SuccessResponseModel.fromJson(response.data);
      },
      operationName: 'verify otp',
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  static Future<({bool? data, FailedResponseModel? error})> resetPassword({
    required String mobileNumber,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.post(
          '$_baseUri/reset-password',
          {
            'mobile_number': mobileNumber,
            'otp': otp,
            'password': password,
            'password_confirmation': passwordConfirmation,
          },
          isAuth: true,
        );
        return true;
      },
      operationName: 'reset password',
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  static Future<({bool? data, FailedResponseModel? error})> resendOtp({
    required String mobileNumber,
  }) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.post(
          '$_baseUri/resend-otp',
          {
            'mobile_number': mobileNumber,
          },
          isAuth: true,
        );
        return true;
      },
      operationName: 'resend otp',
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  static Future<({bool? data, FailedResponseModel? error})> logout() async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.post('$_baseUri/logout', {}, isAuth: true);
        return true;
      },
      operationName: 'logout',
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }
}
