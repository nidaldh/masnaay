import 'package:dio/dio.dart';
import 'package:mahaly/models/reservation/customer_reservation.dart';
import 'package:mahaly/models/reservation/reservation.dart';
import 'package:mahaly/models/reservation/reservation_status.dart';
import 'package:mahaly/models/reservation/reservation_detail.dart';
import 'package:mahaly/utils/api_client.dart';

class ReservationApiService {
  ReservationApiService();

  /// Implements GET /api/v1/reservations
  Future<List<Reservation>> listReservations() async {
    try {
      final response = await ApiClient.get(
        '/api/v1/reservations',
        isAuth: true,
      );
      final List<dynamic> data = response.data['data'];
      return data.map((json) => Reservation.fromJson(json)).toList();
    } on DioException catch (e) {
      ApiClient.logError(e, e.stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      rethrow;
    }
  }

  /// Implements POST /api/v1/reservations
  Future<Reservation> createReservation(
      {required Map<String, dynamic> data}) async {
    try {
      final response = await ApiClient.post(
        '/api/v1/reservations',
        data,
        isAuth: true, // Assuming authentication is required
      );
      // Assuming the API returns the created reservation in the 'data' field
      return Reservation.fromJson(response.data['data']);
    } on DioException catch (e) {
      ApiClient.logError(e, e.stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      rethrow;
    }
  }

  /// Implements GET /api/v1/reservations/{reservation}
  Future<ReservationDetail> getReservation({required int reservationId}) async {
    try {
      final response = await ApiClient.get(
        '/api/v1/reservations/$reservationId',
        isAuth: true,
      );
      return ReservationDetail.fromJson(response.data['data']);
    } on DioException catch (e) {
      ApiClient.logError(e, e.stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      rethrow;
    }
  }

  /// Implements PUT /api/v1/reservations/{reservation}
  Future<Reservation> updateReservation(
      {required int reservationId, required Map<String, dynamic> data}) async {
    try {
      final response = await ApiClient.put(
        '/api/v1/reservations/$reservationId',
        data,
        isAuth: true, // Assuming authentication is required
      );
      // Assuming the API returns the updated reservation in the 'data' field
      return Reservation.fromJson(response.data['data']);
    } on DioException catch (e) {
      ApiClient.logError(e, e.stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      rethrow;
    }
  }

  /// Implements PATCH /api/v1/reservations/{reservation}/status
  Future<Reservation> updateReservationStatus(
      {required int reservationId,
      required ReservationStatus status,
      String? changeReason}) async {
    try {
      final data = {
        'status': status.code,
        if (changeReason != null) 'change_reason': changeReason,
      };

      final response = await ApiClient.patch(
        // Assuming patch method exists or using put/post for patch
        '/api/v1/reservations/$reservationId/status',
        data,
        isAuth: true, // Assuming authentication is required
      );
      // Assuming the API returns the updated reservation in the 'data' field
      return Reservation.fromJson(response.data['data']);
    } on DioException catch (e) {
      ApiClient.logError(e, e.stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      rethrow;
    }
  }

  /// Implements DELETE /api/v1/reservations/{reservation}
  Future<void> cancelReservation({required int reservationId}) async {
    try {
      await ApiClient.delete(
        '/api/v1/reservations/$reservationId',
        isAuth: true, // Assuming authentication is required
      );
      // API client handles success (200/204) or throws error
    } on DioException catch (e) {
      ApiClient.logError(e, e.stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      rethrow;
    }
  }

  /// Implements GET /api/v1/reservations/product-reservations
  Future<List<Reservation>> getProductReservations({
    String? productId,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      // Build query parameters
      final Map<String, dynamic> queryParams = {};
      if (productId != null) queryParams['product_id'] = productId;
      if (status != null) queryParams['status'] = status;
      if (fromDate != null) {
        queryParams['from_date'] = fromDate.toIso8601String().split('T')[0];
      }
      if (toDate != null) {
        queryParams['to_date'] = toDate.toIso8601String().split('T')[0];
      }

      final response = await ApiClient.get(
        '/api/v1/reservations/product-reservations',
        query: queryParams,
        isAuth: true,
      );

      final List<dynamic> data = response.data['data'];
      return data.map((json) => Reservation.fromJson(json)).toList();
    } on DioException catch (e) {
      ApiClient.logError(e, e.stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      rethrow;
    }
  }

  /// Implements GET /api/v1/contacts/{id}/reservations
  Future<List<CustomerReservation>> getCustomerReservations(
      {required dynamic contactId}) async {
    try {
      final response = await ApiClient.get(
        '/api/v1/contacts/$contactId/reservations',
        isAuth: true,
      );
      // Assuming the response is directly the list or nested under 'data'
      // Adjust based on actual API structure if needed
      final List<dynamic> data = response.data is List
          ? response.data
          : response.data['reservations'] ?? [];
      return CustomerReservation.fromJsonList(data);
    } on DioException catch (e) {
      ApiClient.logError(e, e.stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      rethrow;
    }
  }
}
