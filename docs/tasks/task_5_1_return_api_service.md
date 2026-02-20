# Task 5.1: Create Return API Service

## 📋 Objective

Create a dedicated API service for return operations to centralize all return-related API calls.

## 🗂️ Files to Create

### Create Return API Service

**File:** `lib/services/return_api_service.dart`

```dart
import 'package:dio/dio.dart';
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/utils/api_client.dart';

class ReturnApiService {
  static const String baseUrl = '/api/v1/returns';

  /// Get all returns with optional filtering
  static Future<List<ReturnModel>> getReturns({
    String? search,
    String? returnType,
    int? contactId,
    String? dateFrom,
    String? dateTo,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
        'limit': limit,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (returnType != null && returnType.isNotEmpty) {
        queryParams['return_type'] = returnType;
      }
      if (contactId != null) {
        queryParams['contact_id'] = contactId;
      }
      if (dateFrom != null && dateFrom.isNotEmpty) {
        queryParams['date_from'] = dateFrom;
      }
      if (dateTo != null && dateTo.isNotEmpty) {
        queryParams['date_to'] = dateTo;
      }

      final response = await ApiClient.get(
        baseUrl,
        queryParameters: queryParams,
      );

      final returnsData = response.data['returns'] as List;
      return returnsData.map((json) => ReturnModel.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get a specific return by ID
  static Future<ReturnModel> getReturnById(int returnId) async {
    try {
      final response = await ApiClient.get('$baseUrl/$returnId');
      return ReturnModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Create a new return
  static Future<ReturnModel> createReturn(Map<String, dynamic> returnData) async {
    try {
      final response = await ApiClient.post(baseUrl, returnData);
      return ReturnModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update an existing return
  static Future<ReturnModel> updateReturn(int returnId, Map<String, dynamic> returnData) async {
    try {
      final response = await ApiClient.put('$baseUrl/$returnId', returnData);
      return ReturnModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete a return
  static Future<void> deleteReturn(int returnId) async {
    try {
      await ApiClient.delete('$baseUrl/$returnId');
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get returns by contact ID
  static Future<List<ReturnModel>> getReturnsByContact(int contactId) async {
    try {
      final response = await ApiClient.get(
        baseUrl,
        queryParameters: {'contact_id': contactId},
      );

      final returnsData = response.data['returns'] as List;
      return returnsData.map((json) => ReturnModel.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get return statistics
  static Future<Map<String, dynamic>> getReturnStatistics({
    String? dateFrom,
    String? dateTo,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {};

      if (dateFrom != null && dateFrom.isNotEmpty) {
        queryParams['date_from'] = dateFrom;
      }
      if (dateTo != null && dateTo.isNotEmpty) {
        queryParams['date_to'] = dateTo;
      }

      final response = await ApiClient.get(
        '$baseUrl/statistics',
        queryParameters: queryParams,
      );

      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get returns for a specific date range
  static Future<List<ReturnModel>> getReturnsByDateRange(
    String startDate,
    String endDate,
  ) async {
    try {
      final response = await ApiClient.get(
        baseUrl,
        queryParameters: {
          'date_from': startDate,
          'date_to': endDate,
        },
      );

      final returnsData = response.data['returns'] as List;
      return returnsData.map((json) => ReturnModel.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get recent returns
  static Future<List<ReturnModel>> getRecentReturns({int limit = 10}) async {
    try {
      final response = await ApiClient.get(
        '$baseUrl/recent',
        queryParameters: {'limit': limit},
      );

      final returnsData = response.data['returns'] as List;
      return returnsData.map((json) => ReturnModel.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Bulk delete returns
  static Future<void> bulkDeleteReturns(List<int> returnIds) async {
    try {
      await ApiClient.delete(
        '$baseUrl/bulk',
        data: {'return_ids': returnIds},
      );
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Export returns to CSV/Excel
  static Future<String> exportReturns({
    String? format = 'csv', // 'csv' or 'excel'
    String? returnType,
    String? dateFrom,
    String? dateTo,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'format': format,
      };

      if (returnType != null && returnType.isNotEmpty) {
        queryParams['return_type'] = returnType;
      }
      if (dateFrom != null && dateFrom.isNotEmpty) {
        queryParams['date_from'] = dateFrom;
      }
      if (dateTo != null && dateTo.isNotEmpty) {
        queryParams['date_to'] = dateTo;
      }

      final response = await ApiClient.get(
        '$baseUrl/export',
        queryParameters: queryParams,
      );

      return response.data['download_url'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get return summary for dashboard
  static Future<Map<String, dynamic>> getReturnSummary() async {
    try {
      final response = await ApiClient.get('$baseUrl/summary');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Validate return data before submission
  static Future<Map<String, dynamic>> validateReturn(Map<String, dynamic> returnData) async {
    try {
      final response = await ApiClient.post('$baseUrl/validate', returnData);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get return products by return ID
  static Future<List<Map<String, dynamic>>> getReturnProducts(int returnId) async {
    try {
      final response = await ApiClient.get('$baseUrl/$returnId/products');
      return List<Map<String, dynamic>>.from(response.data['products']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle API errors and convert them to user-friendly messages
  static Exception _handleError(dynamic error) {
    if (error is DioError) {
      switch (error.type) {
        case DioErrorType.connectionTimeout:
        case DioErrorType.sendTimeout:
        case DioErrorType.receiveTimeout:
          return Exception('انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى.');
        
        case DioErrorType.badResponse:
          final statusCode = error.response?.statusCode;
          final errorMessage = error.response?.data?['message'];
          
          switch (statusCode) {
            case 400:
              return Exception(errorMessage ?? 'طلب غير صحيح');
            case 401:
              return Exception('غير مصرح لك بالوصول');
            case 403:
              return Exception('ليس لديك صلاحية لتنفيذ هذا الإجراء');
            case 404:
              return Exception('الإرجاع غير موجود');
            case 409:
              return Exception('يوجد تضارب في البيانات');
            case 422:
              return Exception(errorMessage ?? 'بيانات غير صحيحة');
            case 500:
              return Exception('خطأ في الخادم. يرجى المحاولة لاحقاً');
            default:
              return Exception(errorMessage ?? 'حدث خطأ غير متوقع');
          }
        
        case DioErrorType.cancel:
          return Exception('تم إلغاء الطلب');
        
        case DioErrorType.unknown:
        default:
          return Exception('خطأ في الاتصال. تحقق من الإنترنت');
      }
    }
    
    return Exception('حدث خطأ غير متوقع');
  }
}
```

## 🔧 API Service Features

### Core CRUD Operations

- **getReturns()**: Fetch all returns with filtering options
- **getReturnById()**: Get specific return details
- **createReturn()**: Create new return
- **updateReturn()**: Update existing return
- **deleteReturn()**: Delete return

### Advanced Queries

- **getReturnsByContact()**: Get all returns for specific contact
- **getReturnsByDateRange()**: Filter returns by date range
- **getRecentReturns()**: Get most recent returns
- **getReturnProducts()**: Get products for specific return

### Analytics & Reporting

- **getReturnStatistics()**: Get return statistics and metrics
- **getReturnSummary()**: Get dashboard summary data
- **exportReturns()**: Export returns data to CSV/Excel

### Utility Functions

- **validateReturn()**: Pre-validate return data
- **bulkDeleteReturns()**: Delete multiple returns at once
- **_handleError()**: Centralized error handling with Arabic messages

## 📋 API Endpoints Expected

```
GET    /api/v1/returns                  # List returns with filters
POST   /api/v1/returns                  # Create return
GET    /api/v1/returns/{id}             # Get return by ID
PUT    /api/v1/returns/{id}             # Update return
DELETE /api/v1/returns/{id}             # Delete return
GET    /api/v1/returns/recent           # Get recent returns
GET    /api/v1/returns/statistics       # Get statistics
GET    /api/v1/returns/summary          # Get dashboard summary
GET    /api/v1/returns/export           # Export returns
POST   /api/v1/returns/validate         # Validate return data
GET    /api/v1/returns/{id}/products    # Get return products
DELETE /api/v1/returns/bulk             # Bulk delete
```

## 💡 Usage Examples

```dart
// Get all returns
final returns = await ReturnApiService.getReturns();

// Get filtered returns
final customerReturns = await ReturnApiService.getReturns(
  returnType: 'customer_return',
  search: 'John Doe',
);

// Create a new return
final newReturn = await ReturnApiService.createReturn({
  'return_type': 'customer_return',
  'contact_id': 123,
  'total_amount': 150.0,
  'has_products': true,
  'products': [
    {
      'product_id': 'P001',
      'quantity': 2,
      'unit_price': 75.0,
    }
  ],
});

// Get return statistics
final stats = await ReturnApiService.getReturnStatistics(
  dateFrom: '2024-01-01',
  dateTo: '2024-12-31',
);
```

## ✅ Completion Criteria

- [ ] ReturnApiService class created with all methods
- [ ] All CRUD operations implemented
- [ ] Error handling with Arabic messages
- [ ] Query parameter support for filtering
- [ ] Statistics and reporting methods
- [ ] Bulk operations support
- [ ] Export functionality
- [ ] Validation methods
- [ ] Proper exception handling
- [ ] Documentation comments for all methods
- [ ] Type safety with proper return types
- [ ] Integration with existing ApiClient

## 📝 Notes

- Service centralizes all return-related API operations
- Provides consistent error handling across the app
- Supports advanced filtering and querying
- Includes analytics and reporting capabilities
- Arabic error messages for better user experience
- Designed to work with existing ApiClient infrastructure

## 🔗 Dependencies

- Uses existing `ApiClient` utility
- Requires completion of [Task 1.1: Create Return Models](./task_1_1_create_return_models.md)
- Integrates with Dio for HTTP operations

## ⏭️ Next Tasks

After completion, proceed to [Task 6.1: Update Navigation Items](./task_6_1_update_navigation.md)
