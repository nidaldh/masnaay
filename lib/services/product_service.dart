import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/product_sales_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/product/product_list_response_model.dart';
import 'package:mahaly/services/mixin/api_error_handler_mixin.dart';
import 'package:mahaly/utils/api_client.dart';

class ProductService with ApiErrorHandlerMixin {
  static const String _baseUri = '/api/v1/products';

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
    } catch (e) {
      debugPrint('Error in $operationName: ${e.toString()}');

      final instance = ProductService();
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

  /// Get all products
  static Future<({ProductListResponseModel? data, FailedResponseModel? error})>
      getAll() async {
    return _handleApiCall<ProductListResponseModel>(
      apiCall: () async {
        final response = await ApiClient.get(_baseUri);
        return ProductListResponseModel.fromJson(response.data);
      },
      operationName: 'get all products',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get a specific product by ID
  static Future<({ProductModel? data, FailedResponseModel? error})> getById(
    dynamic id,
  ) async {
    return _handleApiCall<ProductModel>(
      apiCall: () async {
        final response = await ApiClient.get('$_baseUri/$id');
        return ProductModel.fromJson(response.data['product']);
      },
      operationName: 'get product by id',
      notFoundMessage: 'resource_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Create a new product
  static Future<({bool? data, FailedResponseModel? error})> create(
    Map<String, dynamic> productData,
  ) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.post(_baseUri, productData);
        return true;
      },
      operationName: 'create product',
      notFoundMessage: 'validation_failed'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Update an existing product
  static Future<({bool? data, FailedResponseModel? error})> update(
    dynamic id,
    Map<String, dynamic> productData,
  ) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.put('$_baseUri/$id', productData);
        return true;
      },
      operationName: 'update product',
      notFoundMessage: 'resource_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Delete a product
  static Future<({bool? data, FailedResponseModel? error})> delete(
    dynamic id,
  ) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.delete('$_baseUri/$id');
        return true;
      },
      operationName: 'delete product',
      notFoundMessage: 'resource_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get parent products only
  /// Note: The logic in provider was slightly different for getParentProducts (returning list from 'products' key)
  /// vs getAll (returning ProductListResponseModel). Assuming standard getAll is sufficient or providing this specific helper.
  static Future<({List<ProductModel>? data, FailedResponseModel? error})>
      getParentProducts() async {
    return _handleApiCall<List<ProductModel>>(
      apiCall: () async {
        final response = await ApiClient.get(_baseUri);
        final list = response.data['products'] as List;
        return list.map((e) => ProductModel.fromJson(e)).toList();
      },
      operationName: 'get parent products',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get variations for a parent
  static Future<({Map<String, dynamic>? data, FailedResponseModel? error})>
      getVariations(String parentId) async {
    return _handleApiCall<Map<String, dynamic>>(
      apiCall: () async {
        final response = await ApiClient.get('$_baseUri/$parentId/variations');
        return response.data;
      },
      operationName: 'get product variations',
      notFoundMessage: 'resource_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Bulk create variations
  static Future<({List<ProductModel>? data, FailedResponseModel? error})>
      createVariations({
    required String parentId,
    required List<Map<String, dynamic>> variationsData,
  }) async {
    return _handleApiCall<List<ProductModel>>(
      apiCall: () async {
        final response = await ApiClient.post(
          '$_baseUri/$parentId/variations',
          {'variations': variationsData},
        );
        final list = response.data['variations'] as List;
        return list.map((e) => ProductModel.fromJson(e)).toList();
      },
      operationName: 'create variations',
      notFoundMessage: 'validation_failed'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get product sales
  static Future<({ProductSales? data, FailedResponseModel? error})> getSales({
    required dynamic productId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return _handleApiCall<ProductSales>(
      apiCall: () async {
        final queryParameters = <String, dynamic>{};
        queryParameters['start_date'] =
            DateFormat('yyyy-MM-dd').format(startDate);
        queryParameters['end_date'] = DateFormat('yyyy-MM-dd').format(endDate);

        final response = await ApiClient.get(
          '$_baseUri/$productId/sales',
          query: queryParameters,
        );
        return ProductSales.fromJson(response.data);
      },
      operationName: 'get product sales',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get product history
  static Future<({List<dynamic>? data, FailedResponseModel? error})> getHistory(
      dynamic id) async {
    return _handleApiCall<List<dynamic>>(
      apiCall: () async {
        final response = await ApiClient.get('$_baseUri/$id/history');
        return response.data['productHistory'] as List;
      },
      operationName: 'get product history',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }
}
