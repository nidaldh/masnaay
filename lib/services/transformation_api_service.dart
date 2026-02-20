import 'package:dio/dio.dart';
import 'package:mahaly/const/api_uris.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/transformation/product_transformation.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart'; // For formatting date to YYYY-MM-DD

class TransformationApiService {
  // Fetch all product transformations
  Future<List<ProductTransformation>> fetchTransformations() async {
    try {
      final response = await ApiClient.get(
        ApiUris.productTransformations,
        isAuth: true, // Assuming authentication is required
      );

      if (response.statusCode == 200 && response.data['data'] != null) {
        final List<dynamic> dataList = response.data['data'] as List<dynamic>;
        return dataList
            .map((json) =>
                ProductTransformation.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('فشل في تحميل التحويلات');
      }
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      // Depending on desired behavior, rethrow, return empty list, or null
      rethrow; // Rethrowing to let the caller handle it
    }
  }

  // Create a new product transformation
  Future<ProductTransformation?> createTransformation({
    required DateTime transformationDate,
    required String costAllocationMethod,
    String? notes,
    required List<Map<String, dynamic>>
        inputs, // Expecting list like [{'product_id': id, 'quantity': qty}]
    required List<Map<String, dynamic>>
        outputs, // Expecting list like [{'product_id': id, 'quantity': qty}]
  }) async {
    final Map<String, dynamic> data = {
      'transformation_date':
          dateFormatter.format(transformationDate), // Format date
      'cost_allocation_method': costAllocationMethod,
      'inputs': inputs,
      'outputs': outputs,
    };
    if (notes != null && notes.isNotEmpty) {
      data['notes'] = notes;
    }

    try {
      final response = await ApiClient.post(
        ApiUris.productTransformations,
        data,
        isAuth: true, // Assuming authentication is required
      );

      return ProductTransformation.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      // Handle Dio-specific errors
      if (e.response != null) {
        final failedResponse = FailedResponseModel.fromJson(e.response!.data);
        throw Exception(failedResponse.message ?? 'فشل في إنشاء التحويل');
      } else {
        throw Exception('فشل في إنشاء التحويل: ${e.message}');
      }
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      return null; // Return null on failure
    }
  }

  // Get details for a specific product transformation
  Future<ProductTransformation?> getTransformationDetails(int id) async {
    try {
      final response = await ApiClient.get(
        '${ApiUris.productTransformations}/$id',
        isAuth: true, // Assuming authentication is required
      );

      if (response.statusCode == 200 && response.data['data'] != null) {
        return ProductTransformation.fromJson(
            response.data['data'] as Map<String, dynamic>);
      } else {
        throw Exception('فشل في تحميل تفاصيل التحويل رقم: $id');
      }
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      return null; // Return null on failure
    }
  }
}
