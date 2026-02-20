import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/utils/api_client.dart';

class ReturnApiService {
  static const String _baseEndpoint = '/api/v1/returns';

  /// Create a new return
  static Future<ReturnModel> createReturn(
      Map<String, dynamic> returnData) async {
    final response = await ApiClient.post(_baseEndpoint, returnData);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ReturnModel.fromJson(response.data['return']);
    } else {
      throw Exception('Failed to create return: ${response.data}');
    }
  }

  /// Get all returns
  static Future<List<ReturnModel>> getAllReturns({
    int? page,
    int? limit,
    String? contactId,
    ReturnType? returnType,
    String? startDate,
    String? endDate,
  }) async {
    final queryParams = <String, dynamic>{};

    if (page != null) queryParams['page'] = page;
    if (limit != null) queryParams['limit'] = limit;
    if (contactId != null) queryParams['contact_id'] = contactId;
    if (returnType != null) queryParams['return_type'] = returnType.name;
    if (startDate != null) queryParams['start_date'] = startDate;
    if (endDate != null) queryParams['end_date'] = endDate;

    final response = await ApiClient.get(_baseEndpoint, query: queryParams);

    if (response.statusCode == 200) {
      final List<dynamic> returnsJson = response.data['returns'] ?? [];
      return returnsJson.map((json) => ReturnModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch returns: ${response.data}');
    }
  }

  /// Get a specific return by ID
  static Future<ReturnModel> getReturnById(String returnId) async {
    final response = await ApiClient.get('$_baseEndpoint/$returnId');

    if (response.statusCode == 200) {
      return ReturnModel.fromJson(response.data['return']);
    } else {
      throw Exception('Failed to fetch return: ${response.data}');
    }
  }

  /// Update an existing return
  static Future<ReturnModel> updateReturn(
    String returnId,
    Map<String, dynamic> returnData,
  ) async {
    final response =
        await ApiClient.put('$_baseEndpoint/$returnId', returnData);

    if (response.statusCode == 200) {
      return ReturnModel.fromJson(response.data['return']);
    } else {
      throw Exception('Failed to update return: ${response.data}');
    }
  }

  /// Delete a return
  static Future<void> deleteReturn(String returnId) async {
    final response = await ApiClient.delete('$_baseEndpoint/$returnId');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete return: ${response.data}');
    }
  }

  /// Get returns for a specific contact
  static Future<List<ReturnModel>> getContactReturns(
    String contactId, {
    ReturnType? returnType,
  }) async {
    final queryParams = <String, dynamic>{
      'contact_id': contactId,
    };

    if (returnType != null) {
      queryParams['return_type'] = returnType.name;
    }

    final response = await ApiClient.get(_baseEndpoint, query: queryParams);

    if (response.statusCode == 200) {
      final List<dynamic> returnsJson = response.data['returns'] ?? [];
      return returnsJson.map((json) => ReturnModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch contact returns: ${response.data}');
    }
  }

  /// Get return statistics
  static Future<Map<String, dynamic>> getReturnStatistics({
    String? startDate,
    String? endDate,
    String? contactId,
  }) async {
    final queryParams = <String, dynamic>{};

    if (startDate != null) queryParams['start_date'] = startDate;
    if (endDate != null) queryParams['end_date'] = endDate;
    if (contactId != null) queryParams['contact_id'] = contactId;

    final response = await ApiClient.get(
      '$_baseEndpoint/statistics',
      query: queryParams,
    );

    if (response.statusCode == 200) {
      return response.data['statistics'] ?? {};
    } else {
      throw Exception('Failed to fetch return statistics: ${response.data}');
    }
  }
}
