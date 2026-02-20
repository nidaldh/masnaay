import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mahaly/const/api_uris.dart';
import 'package:mahaly/services/api_service.dart';
import 'package:mahaly/utils/token_manager.dart';
import 'package:mahaly/models/user_list_item_model.dart';
import 'package:mahaly/services/navigation_service.dart';
import 'package:mahaly/const/app_paths.dart';

class ApiClient {
  ApiClient._();
  static late ApiService _instance;
  static bool _defaultIsAuth = false;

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
        NavigationService.instance.go(AppPaths.login);
      },
      onError: (message) {
        // Log the error for debugging purposes
        if (kDebugMode) {
          debugPrint('API Error: $message');
        }

        // For production builds, you might want to report to crash analytics
        // Example: FirebaseCrashlytics.instance.recordError(message, null);

        // Note: UI error feedback (snackbars) should be handled at the provider/screen level
        // where BuildContext is available, using methods like ContactErrorHandler.handleApiError()
      },
    );
  }

  static Future<Response> get(
    String path, {
    Map<String, dynamic>? query,
    bool? isAuth,
  }) async {
    return await _processRequest(
        (service) => service.getRequest(path, query: query),
        isAuth ?? _defaultIsAuth);
  }

  static Future<Response> post(
    String path,
    Map<String, dynamic> data, {
    bool? isAuth,
  }) async {
    return await _processRequest(
        (service) => service.postRequest(path, data), isAuth ?? _defaultIsAuth);
  }

  static Future<Response> put(
    String path,
    Map<String, dynamic> data, {
    bool? isAuth,
  }) async {
    return await _processRequest(
        (service) => service.putRequest(path, data), isAuth ?? _defaultIsAuth);
  }

  static Future<Response> patch(
    String path,
    Map<String, dynamic> data, {
    bool? isAuth,
  }) async {
    return await _processRequest((service) => service.patchRequest(path, data),
        isAuth ?? _defaultIsAuth);
  }

  static Future<Response> delete(
    String path, {
    Map<String, dynamic>? data,
    bool? isAuth,
  }) async {
    return await _processRequest(
        (service) => service.deleteRequest(path, data: data),
        isAuth ?? _defaultIsAuth);
  }

  static Future<List<UserListItemModel>> getUsersByStore(int storeId) async {
    // Assuming the endpoint /api/v1/stores/users implicitly uses the authenticated user's store context
    // or storeId is passed as a query parameter if needed by the backend.
    // If storeId needs to be part of the path, it should be like /api/v1/stores/$storeId/users
    final response = await get('/api/v1/stores/users');
    if (response.data != null && response.data['data'] is List) {
      final List<dynamic> userList = response.data['data'];
      return userList
          .map((userData) =>
              UserListItemModel.fromJson(userData as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
          'Failed to load users for store: Invalid response format.');
    }
  }

  static Future<Response> _processRequest(
      Future<Response> Function(ApiService service) requestFunc,
      bool isAuth) async {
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

      final token = await TokenManager.getToken();
      if (token != null) {
        await tempInstance.setToken(token);
      }
      return await requestFunc(tempInstance);
    }
    return await requestFunc(_instance);
  }

  static Future<void> setToken(String token) async {
    await _instance.setToken(token);
  }

  static Future<void> clearToken() async {
    _instance.clearToken();
  }

  static void logError(dynamic error, dynamic stackTrace) {
    debugPrint('Error: $error');
    debugPrint('Stack Trace: $stackTrace');
    if (error is DioException) {
      if (kDebugMode) {
        debugPrint('DioError: ${error.type}, Message: ${error.message}');
        debugPrint('Response Data: ${error.response?.data}');
      }
    }
  }
}
