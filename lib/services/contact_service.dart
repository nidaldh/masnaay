import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/reservation/customer_reservation.dart';

import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/services/mixin/api_error_handler_mixin.dart';
import 'package:mahaly/utils/api_client.dart';

class ContactService with ApiErrorHandlerMixin {
  static const String _baseUri = '/api/v1/contacts';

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

      final instance = ContactService();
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

  /// Get all contacts with optional filtering
  static Future<({List<ContactModel>? data, FailedResponseModel? error})>
      getAll({
    String? query,
    String? filter,
  }) async {
    return _handleApiCall<List<ContactModel>>(
      apiCall: () async {
        final Map<String, dynamic> queryParams = {};
        if (query != null && query.isNotEmpty) {
          queryParams['search'] = query;
        }
        if (filter != null && filter.isNotEmpty) {
          queryParams['filter'] = filter;
        }

        final response = await ApiClient.get(
          _baseUri,
          query: queryParams.isNotEmpty ? queryParams : null,
          isAuth: true,
        );

        final List<dynamic> contactList = response.data['contacts'];
        final contacts =
            contactList.map((json) => ContactModel.fromJson(json)).toList();
        return contacts;
      },
      operationName: 'get all contacts',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get a specific contact by ID
  static Future<({ContactModel? data, FailedResponseModel? error})> getById(
    dynamic id,
  ) async {
    return _handleApiCall<ContactModel>(
      apiCall: () async {
        final response = await ApiClient.get(
          '$_baseUri/$id',
          isAuth: true,
        );
        return ContactModel.fromJson(response.data['contact']);
      },
      operationName: 'get contact by id',
      notFoundMessage: 'resource_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Create a new contact
  static Future<({ContactModel? data, FailedResponseModel? error})> create(
    Map<String, dynamic> contactData,
  ) async {
    return _handleApiCall<ContactModel>(
      apiCall: () async {
        final response = await ApiClient.post(
          _baseUri,
          contactData,
          isAuth: true,
        );
        return ContactModel.fromJson(response.data['contact']);
      },
      operationName: 'create contact',
      notFoundMessage: 'validation_failed'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Update an existing contact
  static Future<({ContactModel? data, FailedResponseModel? error})> update(
    dynamic id,
    Map<String, dynamic> contactData,
  ) async {
    return _handleApiCall<ContactModel>(
      apiCall: () async {
        final response = await ApiClient.put(
          '$_baseUri/$id',
          contactData,
          isAuth: true,
        );
        return ContactModel.fromJson(response.data['contact']);
      },
      operationName: 'update contact',
      notFoundMessage: 'resource_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Delete a contact
  static Future<({bool? data, FailedResponseModel? error})> delete(
      dynamic id) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.delete(
          '$_baseUri/$id',
          isAuth: true,
        );
        return true;
      },
      operationName: 'delete contact',
      notFoundMessage: 'resource_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get orders for a specific contact
  static Future<({List<OrderModel>? data, FailedResponseModel? error})>
      getOrders(
    dynamic contactId,
  ) async {
    return _handleApiCall<List<OrderModel>>(
      apiCall: () async {
        final response = await ApiClient.get(
          '$_baseUri/$contactId/orders',
          isAuth: true,
        );

        final List<dynamic> orderList = response.data['orders'];
        return orderList.map((json) => OrderModel.fromJson(json)).toList();
      },
      operationName: 'get contact orders',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get payments for a specific contact
  static Future<({List<PaymentModel>? data, FailedResponseModel? error})>
      getPayments(
    dynamic contactId,
  ) async {
    return _handleApiCall<List<PaymentModel>>(
      apiCall: () async {
        final response = await ApiClient.get(
          '$_baseUri/$contactId/payments',
          isAuth: true,
        );

        final List<dynamic> paymentList = response.data['payments'];
        return paymentList.map((json) => PaymentModel.fromJson(json)).toList();
      },
      operationName: 'get contact payments',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Delete a contact payment
  static Future<({bool? data, FailedResponseModel? error})> deletePayment(
    dynamic contactId,
    dynamic paymentId,
    String paymentType,
  ) async {
    return _handleApiCall<bool>(
      apiCall: () async {
        await ApiClient.delete(
          '$_baseUri/$contactId/payments/$paymentId?type=$paymentType',
          isAuth: true,
        );
        return true;
      },
      operationName: 'delete contact payment',
      notFoundMessage: 'resource_not_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get purchases for a specific vendor
  static Future<({List<PurchaseModel>? data, FailedResponseModel? error})>
      getPurchases(
    dynamic vendorId,
  ) async {
    return _handleApiCall<List<PurchaseModel>>(
      apiCall: () async {
        final response = await ApiClient.get(
          '$_baseUri/$vendorId/purchase',
          isAuth: true,
        );

        final List<dynamic> purchaseList =
            response.data['purchases'] ?? response.data['data'];
        return purchaseList
            .map((json) => PurchaseModel.fromJson(json))
            .toList();
      },
      operationName: 'get vendor purchases',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get payments for a specific vendor
  static Future<({List<PaymentModel>? data, FailedResponseModel? error})>
      getVendorPayments(
    dynamic vendorId,
  ) async {
    return _handleApiCall<List<PaymentModel>>(
      apiCall: () async {
        final response = await ApiClient.get(
          '$_baseUri/$vendorId/payments',
          isAuth: true,
        );

        final List<dynamic> paymentList = response.data['payments'];
        return paymentList.map((json) => PaymentModel.fromJson(json)).toList();
      },
      operationName: 'get vendor payments',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get customer reservations for a specific contact
  static Future<({List<CustomerReservation>? data, FailedResponseModel? error})>
      getCustomerReservations(
    dynamic contactId,
  ) async {
    return _handleApiCall<List<CustomerReservation>>(
      apiCall: () async {
        final response = await ApiClient.get(
          '$_baseUri/$contactId/reservations',
          isAuth: true,
        );

        final List<dynamic> data = response.data is List
            ? response.data
            : response.data['reservations'] ?? [];
        return CustomerReservation.fromJsonList(data);
      },
      operationName: 'get customer reservations',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }

  /// Get contact returns (both customer and supplier returns)
  static Future<({List<dynamic>? data, FailedResponseModel? error})>
      getContactReturns(
    dynamic contactId,
  ) async {
    return _handleApiCall<List<dynamic>>(
      apiCall: () async {
        final response = await ApiClient.get(
          '/api/v1/returns',
          query: {'contact_id': contactId.toString()},
          isAuth: true,
        );

        final List<dynamic> returns = response.data['returns'] ?? <dynamic>[];
        return returns;
      },
      operationName: 'get contact returns',
      notFoundMessage: 'no_data_found'.tr(),
      serverErrorMessage: 'server_error'.tr(),
      networkErrorMessage: 'network_error'.tr(),
    );
  }
}
