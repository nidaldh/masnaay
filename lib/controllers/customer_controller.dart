import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/response/customer/customer_list_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/order/order_list_response.dart';
import 'package:mahaly/utils/api_serice.dart';

class CustomerController extends GetxController {
  List<CustomerModel> customers = <CustomerModel>[];
  List<OrderModel> orders = [];
  List<CustomerModel> filteredCustomers = <CustomerModel>[];

  bool isLoading = false;
  bool isLoadingCustomer = false;
  OrderModel? selectedOrderDetails;

  @override
  void onInit() {
    fetchCustomers();
    super.onInit();
  }

  Future<FailedResponseModel?> addCustomer(
    CustomerModel customer,
  ) async {
    isLoading = true;
    update(['loading']);
    try {
      final response =
          await ApiService().postRequest('/api/customers', customer.toMap());
      if (response.statusCode == 200) {
        fetchCustomers();
        return null;
      } else {
        return FailedResponseModel.fromJson(response.data);
      }
    } catch (e) {
      if (e is DioException) {
        return FailedResponseModel.fromJson(e.response!.data);
      }
      Get.snackbar('Error', 'An error occurred while adding customer: $e');
    } finally {
      isLoading = false;
      update(['loading', 'customers_list']);
    }
    return null;
  }

  Future<FailedResponseModel?> updateCustomer(
    CustomerModel customer,
  ) async {
    isLoading = true;
    update(['loading']);
    try {
      final response = await ApiService()
          .putRequest('/api/customers/${customer.id}', customer.toMap());
      if (response.statusCode == 200) {
        int index = customers.indexWhere((c) => c.id == customer.id);
        if (index != -1) {
          customers[index] = customer;
        }
        return null;
      } else {
        return FailedResponseModel.fromJson(response.data);
      }
    } catch (e) {
      if (e is DioException) {
        return FailedResponseModel.fromJson(e.response!.data);
      }
      Get.snackbar('Error', 'An error occurred while updating customer: $e');
    } finally {
      isLoading = false;
      update(['loading', 'customers_list']);
    }
    return null;
  }

  Future<void> deleteCustomer(dynamic customerId) async {
    isLoading = true;
    update(['loading']);
    final response =
        await ApiService().deleteRequest('/api/customers/$customerId');
    if (response.statusCode == 200) {
      customers.removeWhere((c) => c.id == customerId);
    } else {
      Get.snackbar('Error', 'Failed to delete customer');
    }
    isLoading = false;
    update(['loading', 'customers_list']);
  }

  Future<void> fetchCustomers() async {
    isLoading = true;
    update(['loading']);
    try {
      final response = await ApiService().getRequest('/api/customers');
      if (response.statusCode == 200) {
        customers = CustomerListResponse.fromJson(response.data).customers;
        filteredCustomers = customers;
      } else {
        customers = [];
        filteredCustomers = [];
        Get.snackbar('Error', 'Failed to fetch customers');
      }
    } catch (e, s) {
      customers = [];
      filteredCustomers = [];
      ApiService()
          .logError('An error occurred while fetching customers: $e', s);
    } finally {
      isLoading = false;
      update(['loading', 'customers_list']);
    }
  }

  void filterCustomers(String query) {
    if (query.isEmpty) {
      filteredCustomers = customers;
    } else {
      filteredCustomers = customers
          .where((customer) =>
              customer.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    update(['customers_list']);
  }

  Future<CustomerModel?> fetchCustomerDetails(dynamic customerId) async {
    isLoading = true;
    update(['loading']);
    try {
      final response =
          await ApiService().getRequest('/api/customers/$customerId');
      if (response.statusCode == 200) {
        final updatedCustomer =
            CustomerModel.fromJson(response.data['customer']);
        int index = customers.indexWhere((c) => c.id == customerId);
        if (index != -1) {
          customers[index] = updatedCustomer;
        }
        return updatedCustomer;
      } else {
        Get.snackbar('Error', 'Failed to fetch customer details');
      }
    } catch (e, s) {
      print(s);
      ApiService()
          .logError('An error occurred while fetching customer details: $e', s);
    } finally {
      isLoading = false;
      update(['loading']);
    }
    return null;
  }

  Future<void> getCustomerOrders(dynamic customerId) async {
    isLoadingCustomer = true;
    update(['orders_list']);
    try {
      final response =
          await ApiService().getRequest('/api/customers/$customerId/orders');
      if (response.statusCode == 200) {
        orders = OrderListResponse.fromJson(response.data).orders;
      } else {
        orders = [];
        Get.snackbar('Error', 'Failed to fetch orders');
      }
    } catch (e, s) {
      ApiService().logError('An error occurred while fetching orders: $e', s);
    } finally {
      isLoadingCustomer = false;
      update(['orders_list']);
    }
  }

  double getTotalUnpaidAmount() {
    double totalUnpaid = 0.0;

    for (var order in orders) {
      totalUnpaid += order.totalPrice - order.paidAmount;
    }
    return totalUnpaid;
  }

  double getTotalSales() {
    double totalSales = 0.0;

    for (var order in orders) {
      totalSales += order.totalPrice;
    }
    return totalSales;
  }
}
