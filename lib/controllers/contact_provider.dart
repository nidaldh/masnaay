import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/reservation/customer_reservation.dart';
import 'package:mahaly/services/contact_service.dart';
import 'package:mahaly/utils/loading_state_manager.dart';
import 'package:mahaly/utils/contact_filters.dart';

/// Streamlined ContactProvider with online-only functionality
class ContactProvider extends ChangeNotifier {
  final String baseUri = '/api/v1/contacts';
  final LoadingStateManager _loadingManager = LoadingStateManager();
  bool _disposed = false;

  // Core data
  List<ContactModel> contacts = <ContactModel>[];
  List<OrderModel> orders = [];
  List<PaymentModel> payments = [];
  List<PurchaseModel> vendorPurchases = [];
  List<CustomerReservation> reservations = [];

  // Filtered data
  List<ContactModel> filteredContacts = <ContactModel>[];
  List<ContactModel> filteredVendorContacts = [];

  // Selected items
  ContactModel? latestContact;
  ContactModel? selectedVendor;

  ContactProvider() {
    fetchContacts();
  }

  // Computed properties
  List<ContactModel> get customerContacts =>
      ContactFilters.getCustomers(contacts);

  List<ContactModel> get vendorContacts => ContactFilters.getVendors(contacts);

  // Loading state getters
  bool get isLoading => _loadingManager.isLoading(LoadingKeys.contacts);

  bool get isLoadingContact =>
      _loadingManager.isLoading(LoadingKeys.contactDetails);

  bool get isLoadingVendors => _loadingManager.isLoading(LoadingKeys.vendors);

  bool get isLoadingPayments => _loadingManager.isLoading(LoadingKeys.payments);

  bool get isLoadingVendorPayments =>
      _loadingManager.isLoading(LoadingKeys.vendorPayments);

  bool get isLoadingReservations =>
      _loadingManager.isLoading(LoadingKeys.reservations);

  /// Unified method to save contacts (both add and update)
  Future<FailedResponseModel?> saveContact(
    ContactModel contact, {
    BuildContext? context,
    bool isUpdate = false,
  }) async {
    _loadingManager.setLoading(LoadingKeys.saveContact, true);
    if (!_disposed) notifyListeners();

    try {
      final result = isUpdate
          ? await ContactService.update(contact.id, contact.toMap())
          : await ContactService.create(
              contact.toMap(balance: contact.balance));

      if (result.error == null && result.data != null) {
        if (!isUpdate) {
          latestContact = result.data!;
        }
        await refreshContacts();

        return null;
      }
      return result.error;
    } catch (e) {
      return FailedResponseModel(
        success: false,
        message:
            isUpdate ? 'Failed to update contact' : 'Failed to add contact',
        errors: {},
      );
    } finally {
      _loadingManager.setLoading(LoadingKeys.saveContact, false);
      if (!_disposed) notifyListeners();
    }
  }

  /// Add a new contact (wrapper for saveContact)
  Future<FailedResponseModel?> addContact(ContactModel contact) async {
    return saveContact(contact, isUpdate: false);
  }

  /// Update an existing contact (wrapper for saveContact)
  Future<FailedResponseModel?> updateContact(
    BuildContext? context,
    ContactModel contact,
  ) async {
    return saveContact(contact, context: context, isUpdate: true);
  }

  /// Delete a contact
  Future<FailedResponseModel?> deleteContact(
      BuildContext? context, dynamic contactId) async {
    _loadingManager.setLoading(LoadingKeys.deleteContact, true);
    if (!_disposed) notifyListeners();

    try {
      final result = await ContactService.delete(contactId);
      if (result.error == null && result.data == true) {
        fetchContacts();
      } else {
        return result.error;
      }
    } catch (e) {
      return FailedResponseModel(
        success: false,
        message: 'Failed to delete contact',
        errors: {},
      );
    } finally {
      _loadingManager.setLoading(LoadingKeys.deleteContact, false);
      if (!_disposed) notifyListeners();
    }
    return null;
  }

  /// Delete a contact payment
  Future<void> deleteContactPayment({
    BuildContext? context,
    dynamic contactId,
    dynamic paymentId,
    required paymentType,
  }) async {
    _loadingManager.setLoading(LoadingKeys.deleteContact, true);
    if (!_disposed) notifyListeners();

    try {
      final result =
          await ContactService.deletePayment(contactId, paymentId, paymentType);
      if (result.error == null && result.data == true) {
        // Refresh payments after deletion
        await getContactPayments(context, contactId);
      } else {
        throw Exception(result.error?.message ?? 'Failed to delete payment');
      }
    } catch (e) {
      // Error handled by service layer
    } finally {
      _loadingManager.setLoading(LoadingKeys.deleteContact, false);
      if (!_disposed) notifyListeners();
    }
  }

  /// Refresh contacts from API
  Future<void> refreshContacts({BuildContext? context}) async {
    await fetchContacts(context: context);
  }

  /// Update filtered lists based on current contacts
  void _updateFilteredLists() {
    filteredContacts = customerContacts;
    filteredVendorContacts = vendorContacts;
  }

  /// Fetch all contacts from API
  Future<void> fetchContacts({BuildContext? context}) async {
    _loadingManager.setLoading(LoadingKeys.contacts, true);
    if (!_disposed) notifyListeners();

    try {
      final result = await ContactService.getAll();
      if (result.error == null && result.data != null) {
        contacts = result.data!;
        _updateFilteredLists();
      } else {
        throw Exception(result.error?.message ?? 'Failed to fetch contacts');
      }
    } catch (e) {
      // Error handled by service layer
    } finally {
      _loadingManager.setLoading(LoadingKeys.contacts, false);
      if (!_disposed) notifyListeners();
    }
  }

  /// Unified method to filter contacts by type
  void filterContactsByType(ContactType type, String query, String filter) {
    final contacts =
        type == ContactType.customer ? customerContacts : vendorContacts;

    final filtered = ContactFilters.applyFilters(
      contacts,
      query,
      filter,
      isVendor: type == ContactType.vendor,
    );

    if (type == ContactType.customer) {
      filteredContacts = filtered;
    } else {
      filteredVendorContacts = filtered;
    }
    if (!_disposed) notifyListeners();
  }

  /// Fetch contact details by ID
  Future<ContactModel?> fetchContactDetails(
    BuildContext? context,
    dynamic contactId,
  ) async {
    _loadingManager.setLoading(LoadingKeys.contactDetails, true);
    if (!_disposed) notifyListeners();

    try {
      final result = await ContactService.getById(contactId);
      if (result.error == null && result.data != null) {
        final contact = result.data!;
        // Fetch reservations for customer contacts
        if (contact.type == ContactType.customer) {
          await fetchCustomerReservations(contactId);
        }
        return contact;
      } else {
        throw Exception(
            result.error?.message ?? 'Failed to fetch contact details');
      }
    } catch (e) {
      // Error handled by service layer
      return null;
    } finally {
      _loadingManager.setLoading(LoadingKeys.contactDetails, false);
      if (!_disposed) notifyListeners();
    }
  }

  /// Fetch vendor by ID and set as selected
  Future<void> fetchVendorById(dynamic vendorId) async {
    _loadingManager.setLoading(LoadingKeys.contactDetails, true);
    if (!_disposed) notifyListeners();

    try {
      final result = await ContactService.getById(vendorId);
      if (result.error == null && result.data != null) {
        selectedVendor = result.data!;
      } else {
        throw Exception(
            result.error?.message ?? 'Failed to fetch vendor details');
      }
    } catch (e) {
      // Error handled by service layer
    } finally {
      _loadingManager.setLoading(LoadingKeys.contactDetails, false);
      if (!_disposed) notifyListeners();
    }
  }

  /// Get orders for a specific contact
  Future<List<OrderModel>> getContactOrders(
    BuildContext? context,
    dynamic contactId,
  ) async {
    _loadingManager.setLoading(LoadingKeys.orders, true);
    if (!_disposed) notifyListeners();

    try {
      final result = await ContactService.getOrders(contactId);
      if (result.error == null && result.data != null) {
        orders = result.data!;
        return orders;
      } else {
        throw Exception(result.error?.message ?? 'Failed to fetch orders');
      }
    } catch (e) {
      // Error handled by service layer
      return <OrderModel>[];
    } finally {
      _loadingManager.setLoading(LoadingKeys.orders, false);
      if (!_disposed) notifyListeners();
    }
  }

  /// Fetch orders without updating UI state
  Future<List<OrderModel>> fetchOrdersWithoutNotifying(
      dynamic contactId) async {
    try {
      final result = await ContactService.getOrders(contactId);
      if (result.error == null && result.data != null) {
        return result.data!;
      }
    } catch (e) {
      debugPrint('Error fetching orders without notifying: $e');
    }
    return [];
  }

  /// Get payments for a specific contact
  Future<void> getContactPayments(
    BuildContext? context,
    dynamic contactId,
  ) async {
    _loadingManager.setLoading(LoadingKeys.payments, true);
    if (!_disposed) notifyListeners();

    try {
      final result = await ContactService.getPayments(contactId);
      if (result.error == null && result.data != null) {
        payments = result.data!;
      } else {
        throw Exception(result.error?.message ?? 'Failed to fetch payments');
      }
    } catch (e) {
      // Error handled by service layer
    } finally {
      _loadingManager.setLoading(LoadingKeys.payments, false);
      if (!_disposed) notifyListeners();
    }
  }

  /// Fetch purchases for a specific vendor
  Future<List<PurchaseModel>> fetchPurchases(dynamic vendorId) async {
    _loadingManager.setLoading(LoadingKeys.purchases, true);
    if (!_disposed) notifyListeners();

    try {
      final result = await ContactService.getPurchases(vendorId);
      if (result.error == null && result.data != null) {
        vendorPurchases = result.data!;
        return vendorPurchases;
      } else {
        throw Exception(result.error?.message ?? 'Failed to fetch purchases');
      }
    } catch (e) {
      // Error handled by service layer
      return <PurchaseModel>[];
    } finally {
      _loadingManager.setLoading(LoadingKeys.purchases, false);
      if (!_disposed) notifyListeners();
    }
  }

  /// Fetch purchases without updating UI state
  Future<List<PurchaseModel>> fetchPurchasesWithoutNotifying(
      dynamic vendorId) async {
    try {
      final result = await ContactService.getPurchases(vendorId);
      if (result.error == null && result.data != null) {
        return result.data!;
      }
    } catch (e) {
      debugPrint('Error fetching purchases without notifying: $e');
    }
    return [];
  }

  // Cache for merged transactions per contact
  final Map<String, List<dynamic>> _mergedTransactionsCache = {};

  /// Get merged transactions (orders + purchases) for a contact, sorted desc by date
  Future<List<dynamic>> getMergedTransactions(
    dynamic contactId, {
    bool forceRefresh = false,
  }) async {
    final key = contactId.toString();
    if (!forceRefresh && _mergedTransactionsCache.containsKey(key)) {
      return _mergedTransactionsCache[key]!;
    }

    final List<OrderModel> ordersList =
        await fetchOrdersWithoutNotifying(contactId);
    final List<PurchaseModel> purchasesList =
        await fetchPurchasesWithoutNotifying(contactId);

    final List<dynamic> allTransactions = <dynamic>[
      ...ordersList,
      ...purchasesList,
    ];

    allTransactions.sort((a, b) {
      DateTime dateA;
      DateTime dateB;

      if (a is OrderModel) {
        dateA = a.date;
      } else if (a is PurchaseModel) {
        dateA = DateTime.parse(a.date);
      } else {
        return 0;
      }

      if (b is OrderModel) {
        dateB = b.date;
      } else if (b is PurchaseModel) {
        dateB = DateTime.parse(b.date);
      } else {
        return 0;
      }

      return dateB.compareTo(dateA);
    });

    _mergedTransactionsCache[key] = allTransactions;
    return allTransactions;
  }

  /// Fetch payments for a specific vendor
  Future<List<PaymentModel>> fetchVendorPayments(dynamic vendorId) async {
    _loadingManager.setLoading(LoadingKeys.vendorPayments, true);
    if (!_disposed) notifyListeners();

    try {
      final result = await ContactService.getVendorPayments(vendorId);
      if (result.error == null && result.data != null) {
        payments = result.data!;
        return payments;
      } else {
        throw Exception(
            result.error?.message ?? 'Failed to fetch vendor payments');
      }
    } catch (e) {
      // Error handled by service layer
      return <PaymentModel>[];
    } finally {
      _loadingManager.setLoading(LoadingKeys.vendorPayments, false);
      if (!_disposed) notifyListeners();
    }
  }

  /// Fetch customer reservations
  Future<void> fetchCustomerReservations(dynamic contactId) async {
    _loadingManager.setLoading(LoadingKeys.reservations, true);
    if (!_disposed) notifyListeners();

    try {
      final result = await ContactService.getCustomerReservations(contactId);
      if (result.error == null && result.data != null) {
        reservations = result.data!;
      } else {
        throw Exception(
            result.error?.message ?? 'Failed to fetch reservations');
      }
    } catch (e) {
      // Error handled by service layer
    } finally {
      _loadingManager.setLoading(LoadingKeys.reservations, false);
      if (!_disposed) notifyListeners();
    }
  }

  // Return-related data

  // Calculation methods
  double getTotalSales() {
    return orders.fold(0.0, (sum, order) => sum + order.totalPrice);
  }

  double getTotalPayments() {
    return payments.fold(0.0, (sum, payment) => sum + payment.amount);
  }

  double getTotalPurchases() {
    return vendorPurchases.fold(0.0, (sum, purchase) => sum + purchase.total);
  }

  /// Clear all data
  void clearAll() {
    contacts.clear();
    filteredContacts.clear();
    filteredVendorContacts.clear();
    orders.clear();
    payments.clear();
    vendorPurchases.clear();
    reservations.clear();
    latestContact = null;
    selectedVendor = null;
    _loadingManager.clearAll();
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Check if any operation is currently loading
  bool get hasAnyLoading => _loadingManager.hasAnyLoading;

  /// Get all loading states for debugging
  Map<String, bool> get loadingStates => _loadingManager.allStates;
}
