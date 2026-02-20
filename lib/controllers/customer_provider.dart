import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/response/customer/customer_list_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/order/order_list_response.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';

class CustomerProvider extends ChangeNotifier {
  final String baseUri = '/api/v1/customers';
  List<CustomerModel> customers = <CustomerModel>[];
  List<OrderModel> orders = [];
  List<CustomerModel> filteredCustomers = <CustomerModel>[];
  CustomerModel? latestCustomer;

  bool isLoading = false;
  bool isLoadingCustomer = false;
  OrderModel? selectedOrderDetails;

  CustomerProvider() {
    fetchCustomers();
  }

  Future<FailedResponseModel?> addCustomer(CustomerModel customer) async {
    isLoading = true;
    notifyListeners();
    try {
      final response = await ApiClient.post(baseUri, customer.toMap());
      if (response.statusCode == 200) {
        latestCustomer = CustomerModel.fromJson(response.data['customer']);
        await fetchCustomers();
        return null;
      } else {
        return FailedResponseModel.fromJson(response.data);
      }
    } catch (e, s) {
      if (e is DioException) {
        return FailedResponseModel.fromJson(e.response!.data);
      } else {
        ApiClient.logError(e, s);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return null;
  }

  Future<FailedResponseModel?> updateCustomer(CustomerModel customer) async {
    isLoading = true;
    notifyListeners();
    try {
      final response =
          await ApiClient.put('$baseUri/${customer.id}', customer.toMap());
      if (response.statusCode == 200) {
        int index = customers.indexWhere((c) => c.id == customer.id);
        if (index != -1) {
          customers[index] = customer;
        }
        notifyListeners();
        return null;
      } else {
        return FailedResponseModel.fromJson(response.data);
      }
    } catch (e) {
      if (e is DioException) {
        return FailedResponseModel.fromJson(e.response!.data);
      }
      errorSnackBar('An error occurred while updating customer: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return null;
  }

  Future<void> deleteCustomer(dynamic customerId) async {
    isLoading = true;
    notifyListeners();
    try {
      final response = await ApiClient.delete('$baseUri/$customerId');
      if (response.statusCode == 200) {
        customers.removeWhere((c) => c.id == customerId);
      } else {
        errorSnackBar('Failed to delete customer, ${response.data}');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCustomers() async {
    isLoading = true;
    notifyListeners();
    try {
      final response = await ApiClient.get(baseUri);
      if (response.statusCode == 200) {
        customers = CustomerListResponse.fromJson(response.data).customers;
        filteredCustomers = customers;
      } else {
        customers = [];
        filteredCustomers = [];
        errorSnackBar('Failed to fetch customers, ${response.data}');
      }
    } catch (e, s) {
      customers = [];
      filteredCustomers = [];
      ApiClient.logError(e, s);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void filterCustomers(String query, String filter) {
    if (query.isEmpty) {
      filteredCustomers = customers;
    } else {
      filteredCustomers = customers
          .where((customer) =>
              customer.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    if (filter == 'debt') {
      filteredCustomers =
          filteredCustomers.where((customer) => customer.debt > 0).toList();
    } else if (filter == 'no_debt') {
      filteredCustomers =
          filteredCustomers.where((customer) => customer.debt == 0).toList();
    }

    notifyListeners();
  }

  Future<CustomerModel?> fetchCustomerDetails(dynamic customerId) async {
    isLoading = true;
    notifyListeners();
    try {
      final response = await ApiClient.get('$baseUri/$customerId');
      if (response.statusCode == 200) {
        final updatedCustomer =
            CustomerModel.fromJson(response.data['customer']);
        int index = customers.indexWhere((c) => c.id == customerId);
        if (index != -1) {
          customers[index] = updatedCustomer;
        }
        notifyListeners();
        return updatedCustomer;
      } else {
        errorSnackBar('Failed to fetch customer details');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return null;
  }

  Future<void> getCustomerOrders(dynamic customerId) async {
    isLoadingCustomer = true;
    notifyListeners();
    try {
      final response = await ApiClient.get('$baseUri/$customerId/orders');
      if (response.statusCode == 200) {
        orders = OrderListResponse.fromJson(response.data).orders;
      } else {
        orders = [];
        errorSnackBar('Failed to fetch orders');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    } finally {
      isLoadingCustomer = false;
      notifyListeners();
    }
  }

  double getTotalSales() {
    double totalSales = 0.0;
    for (var order in orders) {
      totalSales += order.totalPrice;
    }
    return totalSales;
  }
}
