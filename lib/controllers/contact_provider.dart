import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart'; // Added for BuildContext
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/response/contact/customer_list_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/order/order_list_response.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/reservation/customer_reservation.dart';
import 'package:mahaly/services/reservation_api_service.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ContactProvider extends ChangeNotifier {
  final String baseUri = '/api/v1/contacts';
  List<ContactModel> contacts = <ContactModel>[];
  List<ContactModel> customerContacts = <ContactModel>[];
  List<OrderModel> orders = [];
  List<ContactModel> filteredContacts = <ContactModel>[];
  List<PaymentModel> payments = [];
  ContactModel? latestContact;

  bool isLoading = false;
  bool isLoadingContact = false;
  bool isLoadingPayments = false;
  bool isLoadingReservations = false; // Added for reservations
  List<CustomerReservation> reservations = []; // Added for reservations

  // Vendor specific state
  List<ContactModel> _vendorContacts = [];
  List<ContactModel> filteredVendorContacts = [];
  bool isLoadingVendors = false;
  bool isLoadingVendorPayments = false;
  List<PurchaseModel> vendorPurchases = [];
  ContactModel? selectedVendor;

  ContactProvider() {
    fetchContacts();
    fetchVendors(); // Fetch vendors on initialization as well
  }

  List<ContactModel> get vendorContacts => _vendorContacts;

  Future<FailedResponseModel?> addContact(ContactModel contact) async {
    isLoading = true;
    notifyListeners();
    try {
      final response = await ApiClient.post(
          baseUri, contact.toMap(balance: contact.balance));
      latestContact = ContactModel.fromJson(response.data['contact']);
      await fetchContacts();
      return null;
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

  Future<FailedResponseModel?> updateContact(
      BuildContext? context, ContactModel contact) async {
    // Added context
    isLoading = true;
    notifyListeners();
    try {
      await ApiClient.put('$baseUri/${contact.id}', contact.toMap());
      int index = contacts.indexWhere((c) => c.id == contact.id);
      if (index != -1) {
        contacts[index] = contact;
      }
      notifyListeners();
      return null;
    } catch (e) {
      if (e is DioException) {
        return FailedResponseModel.fromJson(e.response!.data);
      }
      if (context != null) // Check if context is not null before using
        errorSnackBar(context, 'An error occurred while updating contact: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return null;
  }

  Future<void> deleteContact(BuildContext? context, dynamic contactId) async {
    // Added context
    isLoading = true;
    notifyListeners();
    try {
      final response = await ApiClient.delete('$baseUri/$contactId');
      if (response.statusCode == 200) {
        contacts.removeWhere((c) => c.id == contactId);
      } else {
        if (context != null) // Check if context is not null
          errorSnackBar(context, 'Failed to delete contact, ${response.data}');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteContactPayment(
      {BuildContext? context,
      dynamic contactId,
      dynamic paymentId,
      required paymentType}) async {
    // Added context
    isLoading = true;
    notifyListeners();
    try {
      await ApiClient.delete(
          '$baseUri/$contactId/payments/$paymentId?type=$paymentType');

      getContactPayments(context, contactId); // Pass context
    } catch (e, s) {
      ApiClient.logError(e, s);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchContacts({BuildContext? context}) async {
    // Added context
    isLoading = true;
    notifyListeners();
    try {
      final response = await ApiClient.get(baseUri);
      if (response.statusCode == 200) {
        contacts = ContactListResponse.fromJson(response.data).contacts;
        customerContacts = contacts
            .where((contact) => contact.type == ContactType.customer)
            .toList();
        filteredContacts = customerContacts;
      } else {
        contacts = [];
        customerContacts = [];
        filteredContacts = [];
        if (context != null) // Check if context is not null
          errorSnackBar(context, 'Failed to fetch contacts, ${response.data}');
      }
    } catch (e, s) {
      contacts = [];
      customerContacts = [];
      filteredContacts = [];
      ApiClient.logError(e, s);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void filterContacts(String query, String filter) {
    if (query.isEmpty) {
      filteredContacts = customerContacts;
    } else {
      filteredContacts = customerContacts
          .where((contact) =>
              contact.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    if (filter == 'debt') {
      filteredContacts = filteredContacts
          .where((contact) => contact.balanceType == BalanceType.debt)
          .toList();
    } else if (filter == 'no_debt') {
      filteredContacts = filteredContacts
          .where((contact) => contact.balanceType == BalanceType.credit)
          .toList();
    }

    notifyListeners();
  }

  Future<ContactModel?> fetchContactDetails(
      BuildContext? context, dynamic contactId) async {
    // Added context
    isLoading = true;
    notifyListeners();
    ContactModel? contact;
    try {
      final response = await ApiClient.get('$baseUri/$contactId');
      if (response.statusCode == 200) {
        contact = ContactModel.fromJson(response.data['contact']);
        // Fetch reservations after fetching contact details
        await fetchCustomerReservations(
            contactId); // Assuming fetchCustomerReservations handles its own context if needed for snackbars
      } else {
        if (context != null) // Check if context is not null
          errorSnackBar(context, 'Failed to fetch contact details');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return contact; // Return the fetched contact
  }

  Future<List<OrderModel>> getContactOrders(
      BuildContext? context, dynamic contactId) async {
    // Added context
    isLoadingContact = true;
    notifyListeners();
    try {
      final response = await ApiClient.get('$baseUri/$contactId/orders');
      if (response.statusCode == 200) {
        orders = OrderListResponse.fromJson(response.data).orders;
      } else {
        orders = [];
        if (context != null)
          errorSnackBar(context,
              'Failed to fetch orders'); // Check if context is not null
      }
      return orders;
    } catch (e, s) {
      ApiClient.logError(e, s);
    } finally {
      isLoadingContact = false;
      notifyListeners();
    }
    return [];
  }

  Future<List<OrderModel>> fetchOrdersWithoutNotifying(
      dynamic contactId) async {
    try {
      final response = await ApiClient.get('$baseUri/$contactId/orders');
      if (response.statusCode == 200) {
        return OrderListResponse.fromJson(response.data).orders;
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    }
    return [];
  }

  double getTotalSales() {
    double totalSales = 0.0;
    for (var order in orders) {
      totalSales += order.totalPrice;
    }
    return totalSales;
  }

  Future<void> getContactPayments(
      BuildContext? context, dynamic contactId) async {
    // Added context
    isLoadingPayments = true;
    notifyListeners();
    try {
      final response = await ApiClient.get('$baseUri/$contactId/payments');
      if (response.statusCode == 200) {
        final rawList = response.data['payments'] as List;
        payments = rawList.map((json) => PaymentModel.fromJson(json)).toList();
      } else {
        payments = [];
        if (context != null)
          errorSnackBar(context,
              'Failed to fetch payments'); // Check if context is not null
      }
    } catch (e, s) {
      payments = [];
      ApiClient.logError(e, s);
    } finally {
      isLoadingPayments = false;
      notifyListeners();
    }
  }

  double getTotalPayments() {
    double totalPayments = 0.0;
    for (var payment in payments) {
      totalPayments += payment.amount;
    }
    return totalPayments;
  }

  // Vendor specific methods

  Future<void> fetchVendors() async {
    isLoadingVendors = true;
    notifyListeners();

    try {
      final response = await ApiClient.get(baseUri,
          query: {'type': ContactType.vendor.code});
      if (response.statusCode == 200) {
        _vendorContacts = (response.data['contacts'] as List)
            .map((json) => ContactModel.fromJson(json))
            .toList();
        filteredVendorContacts = _vendorContacts;
      } else {
        // Handle error
      }
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      // Handle error
    } finally {
      isLoadingVendors = false;
      notifyListeners();
    }
  }

  Future<void> fetchVendorById(dynamic vendorId) async {
    isLoadingContact =
        true; // Use isLoadingContact for fetching single contact details
    notifyListeners();
    try {
      final response = await ApiClient.get('$baseUri/$vendorId');
      if (response.statusCode == 200) {
        selectedVendor = ContactModel.fromJson(response.data['contact']);
      }
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
    } finally {
      isLoadingContact = false;
      notifyListeners();
    }
  }

  Future<FailedResponseModel?> addVendor(ContactModel vendor) async {
    isLoadingVendors = true;
    notifyListeners();

    try {
      await ApiClient.post(baseUri, vendor.toMap(balance: vendor.balance));
      fetchVendors();
      return null;
    } catch (e, s) {
      if (e is DioException) {
        return FailedResponseModel.fromJson(e.response!.data);
      } else {
        ApiClient.logError(e, s);
      }
    } finally {
      isLoadingVendors = false;
      notifyListeners();
    }
    return null;
  }

  Future<FailedResponseModel?> updateVendor(ContactModel vendor) async {
    isLoadingVendors = true;
    notifyListeners();
    try {
      await ApiClient.put('$baseUri/${vendor.id}', vendor.toMap());
      fetchVendors();
      return null;
    } catch (e, s) {
      if (e is DioException) {
        return FailedResponseModel.fromJson(e.response!.data);
      } else {
        ApiClient.logError(e, s);
      }
    } finally {
      isLoadingVendors = false;
      notifyListeners();
    }
    return null;
  }

  void filterVendors(String query, [String filter = 'all']) {
    filteredVendorContacts = _vendorContacts.where((vendor) {
      // First apply name search filter
      final nameLower = vendor.name.toLowerCase();
      final searchLower = query.toLowerCase();
      final matchesSearch = nameLower.contains(searchLower);

      // Then apply tab-based filter
      switch (filter) {
        case 'debt':
          return matchesSearch && vendor.hasDebit;
        case 'no_debt':
          return matchesSearch && !vendor.hasDebit && vendor.balance != 0;
        case 'all':
        default:
          return matchesSearch;
      }
    }).toList();
    notifyListeners();
  }

  Future<List<PurchaseModel>> fetchPurchases(dynamic vendorId) async {
    isLoadingContact =
        true; // Use isLoadingContact for fetching details for a specific contact
    notifyListeners();
    try {
      final response = await ApiClient.get('$baseUri/$vendorId/purchase');
      if (response.statusCode == 200) {
        vendorPurchases = (response.data['purchases'] as List)
            .map((json) => PurchaseModel.fromJson(json))
            .toList();
      }
      return vendorPurchases;
    } catch (e, s) {
      debugPrint('$e\n$s');
      ApiClient.logError(e, s);
    } finally {
      isLoadingContact = false;
      notifyListeners();
    }
    return [];
  }

  Future<List<PurchaseModel>> fetchPurchasesWithoutNotifying(
      dynamic vendorId) async {
    try {
      final response = await ApiClient.get('$baseUri/$vendorId/purchase');
      if (response.statusCode == 200) {
        return (response.data['purchases'] as List)
            .map((json) => PurchaseModel.fromJson(json))
            .toList();
      }
    } catch (e, s) {
      debugPrint('$e\n$s');
      ApiClient.logError(e, s);
    }
    return [];
  }

  Future<List<PaymentModel>> fetchVendorPayments(dynamic vendorId) async {
    isLoadingVendorPayments = true;
    notifyListeners();

    try {
      final response = await ApiClient.get('$baseUri/$vendorId/payments');
      if (response.statusCode == 200) {
        payments = (response.data['payments'] as List)
            .map((json) => PaymentModel.fromJson(json))
            .toList();
      }
      return payments;
    } catch (e, s) {
      debugPrint('Error fetching vendor payments: $e\n$s');
      ApiClient.logError(e, s);
    } finally {
      isLoadingVendorPayments = false;
      notifyListeners();
    }
    return [];
  }

  // getContactOrders is already present and can be used for both customers and vendors.

  double getTotalPurchases() {
    return vendorPurchases.fold(0.0, (sum, purchase) => sum + purchase.total);
  }

  // getTotalPayments is already present and can be used for both customers and vendors.

  void clearVendor() {
    selectedVendor = null;
  }

  void clearPurchases() {
    vendorPurchases = [];
  }

  // clearPayments is already present and can be used for both customers and vendors.

  // Reservation specific methods
  Future<void> fetchCustomerReservations(dynamic contactId) async {
    isLoadingReservations = true;
    notifyListeners();
    try {
      final apiService = ReservationApiService();
      reservations =
          await apiService.getCustomerReservations(contactId: contactId);
    } catch (e, s) {
      reservations = [];
      ApiClient.logError(e, s); // Removed the third argument
    } finally {
      isLoadingReservations = false;
      notifyListeners();
    }
  }
}
