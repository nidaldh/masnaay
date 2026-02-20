import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mahaly/models/permission_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/api_client.dart'; // To use ApiClient.get/put and logError

class PermissionService {
  // Method to get the current user's permissions (moved from ApiClient)
  static Future<List<String>> getUserPermissions() async {
    try {
      // Uses the static get method from ApiClient
      final response =
          await ApiClient.get('/api/v1/me/permissions', isAuth: true);
      if (response.data is List) {
        if ((response.data as List).every((element) => element is String)) {
          return List<String>.from(response.data);
        } else {
          throw Exception(
              'Failed to load permissions: Invalid response format - not all items are strings.');
        }
      } else {
        throw Exception(
            'Failed to load permissions: Invalid response format - not a list.');
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Error fetching permissions: \$e');
      }
      String errorMessage = "Failed to load permissions";
      if (e.response != null && e.response!.data != null) {
        try {
          // Assuming FailedResponseModel is accessible here or defined/imported
          final failedResponse = FailedResponseModel.fromJson(e.response!.data);
          if (failedResponse.message != null &&
              failedResponse.message!.isNotEmpty) {
            errorMessage =
                "Failed to load permissions: \${failedResponse.message}";
          } else if (e.message != null && e.message!.isNotEmpty) {
            errorMessage = "Failed to load permissions: \${e.message}";
          }
        } catch (_) {
          if (e.message != null && e.message!.isNotEmpty) {
            errorMessage = "Failed to load permissions: \${e.message}";
          }
        }
      } else if (e.message != null && e.message!.isNotEmpty) {
        errorMessage = "Failed to load permissions: \${e.message}";
      }
      throw Exception(errorMessage);
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching permissions: \$e');
      }
      throw Exception('Failed to load permissions: \${e.toString()}');
    }
  }

  // Method to get all available permissions (moved from ApiClient)
  static Future<List<PermissionModel>> getAllAvailablePermissions() async {
    try {
      final response =
          await ApiClient.get('/api/v1/users/all-permissions', isAuth: true);
      if (response.data != null && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((permissionJson) => PermissionModel.fromJson(permissionJson))
            .toList();
      } else {
        throw Exception(
            'Failed to load all available permissions: Invalid response format.');
      }
    } on DioException catch (e) {
      ApiClient.logError(
          e, StackTrace.current); // Using ApiClient's static logError
      throw Exception(
          'Failed to load all available permissions: \${e.message}');
    } catch (e) {
      ApiClient.logError(
          e, StackTrace.current); // Using ApiClient's static logError
      throw Exception(
          'Failed to load all available permissions: \${e.toString()}');
    }
  }

  // Method to get a specific user's assigned permissions (moved from ApiClient)
  static Future<List<int>> getUserAssignedPermissions(String userId) async {
    try {
      final response = await ApiClient.get('/api/v1/users/$userId/permissions',
          isAuth: true);
      if (response.data != null && response.data['data'] is List) {
        if ((response.data['data'] as List)
            .every((element) => element is int)) {
          return List<int>.from(response.data['data']);
        } else {
          throw Exception(
              "Failed to load user's permissions: Invalid response format - not all items are integers.");
        }
      } else {
        throw Exception(
            "Failed to load user's permissions: Invalid response format.");
      }
    } on DioException catch (e) {
      ApiClient.logError(e, StackTrace.current);
      throw Exception("Failed to load user's permissions: \${e.message}");
    } catch (e) {
      ApiClient.logError(e, StackTrace.current);
      throw Exception("Failed to load user's permissions: \${e.toString()}");
    }
  }

  // Method to update a user's permissions (moved from ApiClient)
  static Future<List<int>> updateUserPermissions(
      String userId, List<int> permissionIds) async {
    try {
      final response = await ApiClient.put(
        '/api/v1/users/$userId/permissions',
        {'permission_ids': permissionIds},
        isAuth: true,
      );
      if (response.data != null && response.data['data'] is List) {
        if ((response.data['data'] as List)
            .every((element) => element is int)) {
          return List<int>.from(response.data['data']);
        } else {
          throw Exception(
              "Failed to update user's permissions: Invalid response format - not all items are integers.");
        }
      } else {
        throw Exception(
            "Failed to update user's permissions: Invalid response format.");
      }
    } on DioException catch (e) {
      ApiClient.logError(e, StackTrace.current);
      if (e.response?.statusCode == 422) {
        String errorMessage = 'Validation failed.';
        if (e.response?.data != null && e.response!.data['errors'] != null) {
          errorMessage = e.response!.data['message'] ?? errorMessage;
        }
        throw Exception(errorMessage);
      } else if (e.response?.statusCode == 403) {
        throw Exception(
            e.response?.data?['message'] ?? 'Admin privileges required.');
      }
      throw Exception("Failed to update user's permissions: \${e.message}");
    } catch (e) {
      ApiClient.logError(e, StackTrace.current);
      throw Exception("Failed to update user's permissions: \${e.toString()}");
    }
  }
}
