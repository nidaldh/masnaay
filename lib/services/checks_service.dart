import 'package:flutter/foundation.dart';
import 'package:mahaly/const/enums.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/models/check_request_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/check_list_response.dart';
import 'package:mahaly/services/mixin/api_error_handler_mixin.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart';

class ChecksService with ApiErrorHandlerMixin {
  final String _baseUri;

  ChecksService({required String baseUri}) : _baseUri = baseUri;

  // Factory constructors for convenience
  factory ChecksService.payable() =>
      ChecksService(baseUri: '/api/v1/checks/payable');
  factory ChecksService.receivable() =>
      ChecksService(baseUri: '/api/v1/checks/receivable');

  /// Get all checks with optional status filtering
  Future<({CheckListResponse? data, FailedResponseModel? error})> getAll(
      {CheckStatus? status}) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (status != null) {
        queryParams['status'] = status.code;
      }

      final response = await ApiClient.get(
        _baseUri,
        query: queryParams.isNotEmpty ? queryParams : null,
        isAuth: true,
      );

      if (response.statusCode == 200) {
        // Determine check type based on the service endpoint
        CheckType? checkType;
        if (_baseUri.contains('/payable')) {
          checkType = CheckType.payable;
        } else if (_baseUri.contains('/receivable')) {
          checkType = CheckType.receivable;
        }

        final checkListResponse =
            CheckListResponse.fromJson(response.data, checkType: checkType);
        return (data: checkListResponse, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message: "Failed to load checks: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e, s) {
      print(s);
      debugPrint('Error in getAll: ${e.toString()}');

      final failedResponse = handleApiError(
        e,
        'Failed to load checks',
        notFoundMessage: 'Checks not found',
        serverErrorMessage: 'Server error while loading checks',
        networkErrorMessage: 'Network error while loading checks',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Get a specific check by ID
  Future<({CheckModel? data, FailedResponseModel? error})> getById(
      dynamic id) async {
    try {
      final response = await ApiClient.get(
        '$_baseUri/$id',
        isAuth: true,
      );

      if (response.statusCode == 200 && response.data['check'] != null) {
        // Determine check type based on the service endpoint
        CheckType? checkType;
        if (_baseUri.contains('/payable')) {
          checkType = CheckType.payable;
        } else if (_baseUri.contains('/receivable')) {
          checkType = CheckType.receivable;
        }

        final check =
            CheckModel.fromJson(response.data['check'], type: checkType);
        return (data: check, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message: "Failed to load check: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in getById: ${e.toString()}');

      final failedResponse = handleApiError(
        e,
        'Failed to load check',
        notFoundMessage: 'Check not found',
        serverErrorMessage: 'Server error while loading check',
        networkErrorMessage: 'Network error while loading check',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Create a new check
  Future<({CheckModel? data, FailedResponseModel? error})> create(
      CheckRequestModel checkRequest) async {
    try {
      final response = await ApiClient.post(
        _baseUri,
        checkRequest.toJson(),
        isAuth: true,
      );

      if (response.statusCode == 201 && response.data['check'] != null) {
        // Determine check type based on the service endpoint
        CheckType? checkType;
        if (_baseUri.contains('/payable')) {
          checkType = CheckType.payable;
        } else if (_baseUri.contains('/receivable')) {
          checkType = CheckType.receivable;
        }

        final check =
            CheckModel.fromJson(response.data['check'], type: checkType);
        return (data: check, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message: "Failed to create check: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in create: ${e.toString()}');

      final failedResponse = handleApiError(
        e,
        'Failed to create check',
        notFoundMessage: 'Unable to create check',
        serverErrorMessage: 'Server error while creating check',
        networkErrorMessage: 'Network error while creating check',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Update check details
  Future<({CheckModel? data, FailedResponseModel? error})> update(
      dynamic id, CheckRequestModel checkRequest) async {
    try {
      final response = await ApiClient.put(
        '$_baseUri/$id',
        checkRequest.toJson(),
        isAuth: true,
      );

      if (response.statusCode == 200 && response.data['check'] != null) {
        // Determine check type based on the service endpoint
        CheckType? checkType;
        if (_baseUri.contains('/payable')) {
          checkType = CheckType.payable;
        } else if (_baseUri.contains('/receivable')) {
          checkType = CheckType.receivable;
        }

        final check =
            CheckModel.fromJson(response.data['check'], type: checkType);
        return (data: check, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message: "Failed to update check: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in update: ${e.toString()}');

      final failedResponse = handleApiError(
        e,
        'Failed to update check',
        notFoundMessage: 'Check not found',
        serverErrorMessage: 'Server error while updating check',
        networkErrorMessage: 'Network error while updating check',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Delete a check
  Future<({bool? data, FailedResponseModel? error})> delete(dynamic id) async {
    try {
      final response = await ApiClient.delete(
        '$_baseUri/$id',
        isAuth: true,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return (data: true, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message: "Failed to delete check: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in delete: ${e.toString()}');

      final failedResponse = handleApiError(
        e,
        'Failed to delete check',
        notFoundMessage: 'Check not found',
        serverErrorMessage: 'Server error while deleting check',
        networkErrorMessage: 'Network error while deleting check',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Update check due date
  Future<({CheckModel? data, FailedResponseModel? error})> updateDueDate(
      dynamic id, DateTime newDueDate) async {
    try {
      final response = await ApiClient.put(
        '$_baseUri/$id/due-date',
        {'due_date': dateFormatter.format(newDueDate)},
        isAuth: true,
      );

      if (response.statusCode == 200 && response.data['check'] != null) {
        // Determine check type based on the service endpoint
        CheckType? checkType;
        if (_baseUri.contains('/payable')) {
          checkType = CheckType.payable;
        } else if (_baseUri.contains('/receivable')) {
          checkType = CheckType.receivable;
        }

        final check =
            CheckModel.fromJson(response.data['check'], type: checkType);
        return (data: check, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message:
            "Failed to update check due date: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in updateDueDate: ${e.toString()}');

      final failedResponse = handleApiError(
        e,
        'Failed to update check due date',
        notFoundMessage: 'Check not found',
        serverErrorMessage: 'Server error while updating check due date',
        networkErrorMessage: 'Network error while updating check due date',
      );

      return (data: null, error: failedResponse);
    }
  }

  /// Update check status
  Future<({CheckModel? data, FailedResponseModel? error})> updateStatus(
      dynamic id, CheckStatus status) async {
    try {
      final response = await ApiClient.put(
        '$_baseUri/$id/status',
        {'status': status.code},
        isAuth: true,
      );

      if (response.statusCode == 200 && response.data['check'] != null) {
        // Determine check type based on the service endpoint
        CheckType? checkType;
        if (_baseUri.contains('/payable')) {
          checkType = CheckType.payable;
        } else if (_baseUri.contains('/receivable')) {
          checkType = CheckType.receivable;
        }

        final check =
            CheckModel.fromJson(response.data['check'], type: checkType);
        return (data: check, error: null);
      }

      // HTTP error case
      final failedResponse = FailedResponseModel(
        success: false,
        message:
            "Failed to update check status: Status code ${response.statusCode}",
        errors: {},
      );
      return (data: null, error: failedResponse);
    } catch (e) {
      debugPrint('Error in updateStatus: ${e.toString()}');

      final failedResponse = handleApiError(
        e,
        'Failed to update check status',
        notFoundMessage: 'Check not found',
        serverErrorMessage: 'Server error while updating check status',
        networkErrorMessage: 'Network error while updating check status',
      );

      return (data: null, error: failedResponse);
    }
  }
}
