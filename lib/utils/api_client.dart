import 'package:api_service_package/api_service_package.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mahaly/const/api_uris.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/token_manager.dart';

class ApiClient {
  // Private constructor to prevent instantiation
  ApiClient._();

  // Singleton instance of ApiClient
  static late ApiService _instance;

  // Default isAuth value
  static bool _defaultIsAuth = false;

  // Initialize the API client with proper configuration
  static Future<void> initialize({
    bool isAuth = false,
  }) async {
    _defaultIsAuth = isAuth;
    _instance = ApiService(
      baseUrl: ApiUris.baseUrl,
      getToken: TokenManager.getToken,
      isAuth: isAuth,
      onAuthFailure: (_) async {
        await TokenManager.clearToken();
        router.go('/login');
      },
      onError: (message) {
        // errorSnackBar(message);
      },
    );
  }

  // Static methods with isAuth parameter
  static Future<Response> get(
    String path, {
    Map<String, dynamic>? query,
    bool? isAuth,
  }) async {
    return await _processRequest(() => _instance.getRequest(path, query: query),
        isAuth ?? _defaultIsAuth);
  }

  static Future<Response> post(
    String path,
    Map<String, dynamic> data, {
    bool? isAuth,
  }) async {
    return await _processRequest(
        () => _instance.postRequest(path, data), isAuth ?? _defaultIsAuth);
  }

  static Future<Response> put(
    String path,
    Map<String, dynamic> data, {
    bool? isAuth,
  }) async {
    return await _processRequest(
        () => _instance.putRequest(path, data), isAuth ?? _defaultIsAuth);
  }

  //patch
  static Future<Response> patch(
    String path,
    Map<String, dynamic> data, {
    bool? isAuth,
  }) async {
    return await _processRequest(
        () => _instance.patchRequest(path, data), isAuth ?? _defaultIsAuth);
  }

  static Future<Response> delete(
    String path, {
    Map<String, dynamic>? data,
    bool? isAuth,
  }) async {
    return await _processRequest(
        () => _instance.deleteRequest(path, data: data),
        isAuth ?? _defaultIsAuth);
  }

  // Helper method to handle isAuth for each request
  static Future<Response> _processRequest(
      Future<Response> Function() requestFunc, bool isAuth) async {
    // Create temporary instance if isAuth differs from default
    if (isAuth != _defaultIsAuth) {
      final tempInstance = ApiService(
        baseUrl: _instance.dio.options.baseUrl,
        isAuth: isAuth,
        connectTimeout: _instance.dio.options.connectTimeout!,
        receiveTimeout: _instance.dio.options.receiveTimeout!,
        onAuthFailure: _instance.onAuthFailure,
        onError: _instance.onError,
        getToken: _instance.getToken,
      );

      // Copy headers from main instance
      final token = _instance.dio.options.headers['Authorization'];
      if (token != null) {
        await tempInstance.setToken(token.toString().replaceAll('Bearer ', ''));
      }

      try {
        return await requestFunc();
      } catch (e) {
        rethrow;
      }
    }

    return await requestFunc();
  }

  // Utility methods remain the same
  static Future<void> setToken(String token) async {
    await _instance.setToken(token);
  }

  static Future<void> clearToken() async {
    _instance.clearToken();
  }

  static logError(dynamic error, dynamic stackTrace) {
    debugPrint('Error: $error');
    debugPrint('Stack Trace: $stackTrace');
    if (error is DioException) {
      if (kDebugMode) {
        debugPrint('Error: $error');
        debugPrint('Stack Trace: $stackTrace');
      }
      if (error.response != null) {
        final res = FailedResponseModel.fromJson(error.response!.data);
        errorSnackBar(res.message ?? error.toString());
      }
    } else {
      errorSnackBar(error.toString());
    }
  }
}
