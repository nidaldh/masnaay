import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/token_manager.dart';

class ApiService {
  ApiService({bool isAuth = false}) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenManager.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        options.headers['Accept'] = 'application/json';
        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401 && !isAuth) {
          await TokenManager.clearToken();
          router.go('/login');
        }
        return handler.next(e);
      },
    ));
  }

  Future<Response> postRequest(String path, Map<String, dynamic> data) async {
    return await _dio.post(path, data: data);
  }

  Future<Response> getRequest(String path,
      {Map<String, dynamic>? query}) async {
    return await _dio.get(path, queryParameters: query);
  }

  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://mahali.khidmatna.com',
    // baseUrl: 'http://192.168.88.14:8000',
    // baseUrl: 'http://192.168.88.14:8000',
    // baseUrl: 'http://127.0.0.1:8000',
    // baseUrl: 'http://192.168.50.63:8000',
    // baseUrl: 'http://192.168.1.11:8001',
    // baseUrl: 'http://192.168.1.3:8000',
    // baseUrl: 'http://192.168.100.154:8000',
    // baseUrl: 'http://192.168.50.146:8000',
    // baseUrl: 'http://192.168.50.190:8000',
    // baseUrl: 'http://192.168.50.254:8000',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<Response> putRequest(
      String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(endpoint, data: data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> deleteRequest(String endpoint,
      {Map<String, dynamic>? data}) async {
    try {
      final response = await _dio.delete(endpoint, queryParameters: data);
      return response;
    } catch (e, s) {
      logError(e, s);
      rethrow;
    }
  }

  void logError(dynamic error, dynamic stackTrace) {
    if (kDebugMode) {
      debugPrint('Error: $error');
      debugPrint('Stack Trace: $stackTrace');
      if (error is DioException) {
        if (error.response != null) {
          debugPrint('Error: ${error.response!.data}');
        }
      }
    }
    if (error is DioException) {
      if (error.response != null) {
        final res = FailedResponseModel.fromJson(error.response!.data);
        errorSnackBar(res.message ?? error.toString());
      }
    } else {
      errorSnackBar(error.toString());
    }
  }
}
