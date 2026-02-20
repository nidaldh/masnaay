import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/api_uris.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/services/mixin/api_error_handler_mixin.dart';
import 'package:mahaly/utils/api_client.dart';

class VisitService with ApiErrorHandlerMixin {
  static const String _baseUri = ApiUris.visits;

  /// Generic helper method to handle API calls with consistent error handling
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

      final instance = VisitService();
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

  /// Create a new visit
  static Future<({VisitModel? data, FailedResponseModel? error})> create(
    Map<String, dynamic> visitData,
  ) async {
    return _handleApiCall<VisitModel>(
      apiCall: () async {
        final response = await ApiClient.post(
          _baseUri,
          visitData,
          isAuth: true,
        );
        return VisitModel.fromJson(response.data['data']);
      },
      operationName: 'create visit',
      notFoundMessage: 'validation_failed'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get all visits
  static Future<({List<VisitModel>? data, FailedResponseModel? error})> getAll({
    String? contactId,
    String? startDate,
    String? endDate,
    bool? hasNotes,
    Map<String, dynamic>? queryParams,
  }) async {
    return _handleApiCall<List<VisitModel>>(
      apiCall: () async {
        final Map<String, dynamic> params = queryParams ?? {};

        // Legacy parameters for backward compatibility
        if (contactId != null && contactId.isNotEmpty) {
          params['contact_id'] = contactId;
        }
        if (startDate != null && startDate.isNotEmpty) {
          params['start_date'] = startDate;
        }
        if (endDate != null && endDate.isNotEmpty) {
          params['end_date'] = endDate;
        }
        if (hasNotes != null) {
          params['has_notes'] = hasNotes;
        }

        final response = await ApiClient.get(
          _baseUri,
          query: params.isNotEmpty ? params : null,
          isAuth: true,
        );

        final List<dynamic> visitList = response.data['data'] ?? [];
        final visits =
            visitList.map((json) => VisitModel.fromJson(json)).toList();
        return visits;
      },
      operationName: 'get all visits',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Delete a visit by ID
  static Future<({bool? data, FailedResponseModel? error})> delete(
    dynamic visitId,
  ) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        final response = await ApiClient.delete(
          '$_baseUri/$visitId',
          isAuth: true,
        );
        return response.data['success'] == true;
      },
      operationName: 'delete visit',
      notFoundMessage: 'visit_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Delete multiple visits by IDs
  static Future<({bool? data, FailedResponseModel? error})> deleteMultiple(
    List<dynamic> visitIds,
  ) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        final response = await ApiClient.post(
          '$_baseUri/delete-multiple',
          {'visit_ids': visitIds},
          isAuth: true,
        );
        return response.data['success'] == true;
      },
      operationName: 'delete multiple visits',
      notFoundMessage: 'visits_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }
}
