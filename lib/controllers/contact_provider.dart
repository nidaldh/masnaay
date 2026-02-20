import 'package:flutter/material.dart';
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
import 'package:mahaly/utils/loading_state_manager.dart';
import 'package:mahaly/utils/contact_error_handler.dart';
import 'package:mahaly/utils/contact_filters.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';

/// Enhanced ContactProvider with reduced code duplication and improved architecture
class ContactProvider extends ChangeNotifier {
  final String baseUri = '/api/v1/contacts';
  final LoadingStateManager _loadingManager = LoadingStateManager();

  // Offline support
  final OfflineService _offlineService = OfflineService();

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

  /// Generic method to execute operations with error handling and loading state
  Future<T> _executeWithErrorHandling<T>(
    String loadingKey,
    Future<T> Function() operation, {
    String? errorMessage,
    BuildContext? context,
    T? fallbackValue,
  }) async {
    _loadingManager.setLoading(loadingKey, true);
    notifyListeners();

    try {
      return await operation();
    } catch (e, s) {
      ContactErrorHandler.handleApiError(
        e,
        context: context,
        customMessage: errorMessage,
        stackTrace: s,
      );
      if (fallbackValue != null) return fallbackValue;
      rethrow;
    } finally {
      _loadingManager.setLoading(loadingKey, false);
      notifyListeners();
    }
  }

  /// Generic method for API operations that return FailedResponseModel
  Future<FailedResponseModel?> _executeApiOperation(
    String loadingKey,
    Future<void> Function() operation, {
    String? errorMessage,
    BuildContext? context,
  }) async {
    _loadingManager.setLoading(loadingKey, true);
    notifyListeners();

    try {
      await operation();
      return null;
    } catch (e, s) {
      return ContactErrorHandler.handleApiErrorWithResult(
        e,
        context: context,
        customMessage: errorMessage,
        stackTrace: s,
      );
    } finally {
      _loadingManager.setLoading(loadingKey, false);
      notifyListeners();
    }
  }

  /// Unified method to save contacts (both add and update)
  Future<FailedResponseModel?> saveContact(
    ContactModel contact, {
    BuildContext? context,
    bool isUpdate = false,
  }) async {
    // if (_offlineService.connectivityService.isConnected) {
    // Online: existing implementation
    return _executeApiOperation(
      LoadingKeys.saveContact,
      () async {
        final response = isUpdate
            ? await ApiClient.put('$baseUri/${contact.id}', contact.toMap())
            : await ApiClient.post(
                baseUri, contact.toMap(balance: contact.balance));

        if (!isUpdate) {
          latestContact = ContactModel.fromJson(response.data['contact']);
        } else {
          // Update the contact in the local list
          final index = contacts.indexWhere((c) => c.id == contact.id);
          if (index != -1) {
            contacts[index] = contact;
          }
        }

        if (!isUpdate) {
          await refreshContacts();
        }
      },
      errorMessage:
          isUpdate ? 'Failed to update contact' : 'Failed to add contact',
      context: context,
    );
    // } else {
    //   // Offline: queue for sync (same pattern as SalesProvider)
    //   try {
    //     // Prepare contact data for queue
    //     final contactData = contact.toSqliteMap();
    //     contactData['created_at'] = DateTime.now().toIso8601String();
    //     contactData['updated_at'] = DateTime.now().toIso8601String();
    //     contactData['needs_sync'] = 1;
    //     contactData['is_offline_only'] = isUpdate ? 0 : 1;
    //
    //     // Add to offline queue
    //     await _offlineService.addToQueue(
    //       isUpdate ? OperationType.update : OperationType.create,
    //       'contacts',
    //       contactData,
    //     );
    //
    //     // Add to local database
    //     await _offlineService.databaseHelper.insertOrUpdateContact(contactData);
    //
    //     // Update local list
    //     if (isUpdate) {
    //       final index = contacts.indexWhere((c) => c.id == contact.id);
    //       if (index != -1) {
    //         contacts[index] = contact;
    //       }
    //     } else {
    //       // For new contacts, generate a local ID and add to list
    //       contact.localId = 'local_${DateTime.now().millisecondsSinceEpoch}';
    //       contact.needsSync = true;
    //       contact.isOfflineOnly = true;
    //       contacts.add(contact);
    //     }
    //
    //     _updateFilteredLists();
    //     notifyListeners();
    //
    //     return null; // Success
    //   } catch (e, s) {
    //     ContactErrorHandler.handleApiError(e, context: context, stackTrace: s);
    //     return FailedResponseModel(
    //         message: isUpdate
    //             ? 'Failed to update contact offline'
    //             : 'Failed to add contact offline',
    //         errors: {});
    //   }
    // }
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

  /// Add a new vendor (wrapper for saveContact)
  Future<FailedResponseModel?> addVendor(ContactModel vendor) async {
    return saveContact(vendor, isUpdate: false);
  }

  /// Update an existing vendor (wrapper for saveContact)
  Future<FailedResponseModel?> updateVendor(ContactModel vendor) async {
    return saveContact(vendor, isUpdate: true);
  }

  /// Delete a contact
  Future<void> deleteContact(BuildContext? context, dynamic contactId) async {
    await _executeWithErrorHandling(
      LoadingKeys.deleteContact,
      () async {
        final response = await ApiClient.delete('$baseUri/$contactId');
        if (response.statusCode == 200) {
          contacts.removeWhere((c) => c.id == contactId);
          _updateFilteredLists();
        } else {
          throw Exception('Failed to delete contact: ${response.data}');
        }
      },
      errorMessage: 'Failed to delete contact',
      context: context,
    );
  }

  /// Delete a contact payment
  Future<void> deleteContactPayment({
    BuildContext? context,
    dynamic contactId,
    dynamic paymentId,
    required paymentType,
  }) async {
    await _executeWithErrorHandling(
      LoadingKeys.deleteContact,
      () async {
        await ApiClient.delete(
          '$baseUri/$contactId/payments/$paymentId?type=$paymentType',
        );
        // Refresh payments after deletion
        await getContactPayments(context, contactId);
      },
      errorMessage: 'Failed to delete payment',
      context: context,
    );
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
    await _executeWithErrorHandling(
      LoadingKeys.contacts,
      () async {
        // Check if offline features are enabled and determine operation mode
        final isConnected = _offlineService.connectivityService.isConnected;
        final shouldUseOffline =
            OfflineFeatureHelper.shouldUseOffline('contacts') && !isConnected;

        if (shouldUseOffline) {
          // Offline mode: load from database
          await _loadContactsFromDatabase();
          if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
            print('Contacts loaded from offline database');
          }
        } else {
          // Online mode: fetch from API
          await _fetchContactsFromAPI();

          // Cache to database if offline features are enabled
          if (OfflineFeatureHelper.isModuleOfflineSupported('contacts')) {
            await _cacheContactsToDatabase();
          }
        }
      },
      errorMessage: 'Failed to fetch contacts',
      context: context,
      fallbackValue: null,
    );
  }

  /// Load contacts from local database
  Future<void> _loadContactsFromDatabase() async {
    try {
      final results = await _offlineService.databaseHelper.getAllContacts();
      contacts = results.map((e) => ContactModel.fromSqliteMap(e)).toList();
      _updateFilteredLists();
      OfflineFeatureHelper.logOfflineOperation(
          'contacts', 'load_from_db', '${contacts.length} contacts loaded');
    } catch (e) {
      contacts = [];
      _updateFilteredLists();
      OfflineFeatureHelper.logOfflineOperation(
          'contacts', 'load_from_db_failed', e.toString());
    }
  }

  /// Fetch contacts from API
  Future<void> _fetchContactsFromAPI() async {
    try {
      final response = await ApiClient.get(baseUri);
      if (response.statusCode == 200) {
        contacts = ContactListResponse.fromJson(response.data).contacts;
        _updateFilteredLists();
      } else {
        throw Exception('Failed to fetch contacts: ${response.data}');
      }
    } catch (e) {
      // Fallback to offline if API fails and offline is supported
      if (OfflineFeatureHelper.isModuleOfflineSupported('contacts')) {
        try {
          await _loadContactsFromDatabase();
          if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
            print('API failed, falling back to offline data');
          }
        } catch (dbError) {
          OfflineFeatureHelper.logOfflineOperation(
              'contacts', 'fallback_failed', dbError.toString());
        }
      } else {
        // If offline not supported, re-throw the API error
        OfflineFeatureHelper.debugLog(
            'contacts', 'API failed and offline not supported: $e');
        rethrow;
      }
    }
  }

  /// Cache contacts to local database
  Future<void> _cacheContactsToDatabase() async {
    try {
      for (final contact in contacts) {
        await _offlineService.databaseHelper
            .insertOrUpdateContact(contact.toSqliteMap());
      }
      OfflineFeatureHelper.logOfflineOperation(
          'contacts', 'cache_updated', '${contacts.length} contacts cached');
    } catch (e) {
      OfflineFeatureHelper.logOfflineOperation(
          'contacts', 'cache_failed', e.toString());
    }
  }

  /// Apply filters to contacts
  void filterContacts(String query, String filter) {
    filteredContacts = ContactFilters.applyFilters(
      customerContacts,
      query,
      filter,
      isVendor: false,
    );
    notifyListeners();
  }

  /// Apply filters to vendors
  void filterVendors(String query, [String filter = 'all']) {
    filteredVendorContacts = ContactFilters.applyFilters(
      vendorContacts,
      query,
      filter,
      isVendor: true,
    );
    notifyListeners();
  }

  /// Fetch contact details by ID
  Future<ContactModel?> fetchContactDetails(
    BuildContext? context,
    dynamic contactId,
  ) async {
    return _executeWithErrorHandling(
      LoadingKeys.contactDetails,
      () async {
        final response = await ApiClient.get('$baseUri/$contactId');
        if (response.statusCode == 200) {
          final contact = ContactModel.fromJson(response.data['contact']);
          // Fetch reservations for customer contacts
          if (contact.type == ContactType.customer) {
            await fetchCustomerReservations(contactId);
          }
          return contact;
        } else {
          throw Exception('Failed to fetch contact details');
        }
      },
      errorMessage: 'Failed to fetch contact details',
      context: context,
      fallbackValue: null,
    );
  }

  /// Fetch vendor by ID and set as selected
  Future<void> fetchVendorById(dynamic vendorId) async {
    await _executeWithErrorHandling(
      LoadingKeys.contactDetails,
      () async {
        final response = await ApiClient.get('$baseUri/$vendorId');
        if (response.statusCode == 200) {
          selectedVendor = ContactModel.fromJson(response.data['contact']);
        } else {
          throw Exception('Failed to fetch vendor details');
        }
      },
      errorMessage: 'Failed to fetch vendor details',
      fallbackValue: null,
    );
  }

  /// Get orders for a specific contact
  Future<List<OrderModel>> getContactOrders(
    BuildContext? context,
    dynamic contactId,
  ) async {
    return _executeWithErrorHandling(
      LoadingKeys.orders,
      () async {
        final response = await ApiClient.get('$baseUri/$contactId/orders');
        if (response.statusCode == 200) {
          orders = OrderListResponse.fromJson(response.data).orders;
          return orders;
        } else {
          throw Exception('Failed to fetch orders');
        }
      },
      errorMessage: 'Failed to fetch orders',
      context: context,
      fallbackValue: <OrderModel>[],
    );
  }

  /// Fetch orders without updating UI state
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

  /// Get payments for a specific contact
  Future<void> getContactPayments(
    BuildContext? context,
    dynamic contactId,
  ) async {
    await _executeWithErrorHandling(
      LoadingKeys.payments,
      () async {
        final response = await ApiClient.get('$baseUri/$contactId/payments');
        if (response.statusCode == 200) {
          final rawList = response.data['payments'] as List;
          payments =
              rawList.map((json) => PaymentModel.fromJson(json)).toList();
        } else {
          throw Exception('Failed to fetch payments');
        }
      },
      errorMessage: 'Failed to fetch payments',
      context: context,
      fallbackValue: null,
    );
  }

  /// Fetch purchases for a specific vendor
  Future<List<PurchaseModel>> fetchPurchases(dynamic vendorId) async {
    return _executeWithErrorHandling(
      LoadingKeys.purchases,
      () async {
        final response = await ApiClient.get('$baseUri/$vendorId/purchase');
        if (response.statusCode == 200) {
          vendorPurchases = (response.data['purchases'] as List)
              .map((json) => PurchaseModel.fromJson(json))
              .toList();
          return vendorPurchases;
        } else {
          throw Exception('Failed to fetch purchases');
        }
      },
      errorMessage: 'Failed to fetch purchases',
      fallbackValue: <PurchaseModel>[],
    );
  }

  /// Fetch purchases without updating UI state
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
      ApiClient.logError(e, s);
    }
    return [];
  }

  /// Fetch payments for a specific vendor
  Future<List<PaymentModel>> fetchVendorPayments(dynamic vendorId) async {
    return _executeWithErrorHandling(
      LoadingKeys.vendorPayments,
      () async {
        final response = await ApiClient.get('$baseUri/$vendorId/payments');
        if (response.statusCode == 200) {
          payments = (response.data['payments'] as List)
              .map((json) => PaymentModel.fromJson(json))
              .toList();
          return payments;
        } else {
          throw Exception('Failed to fetch vendor payments');
        }
      },
      errorMessage: 'Failed to fetch vendor payments',
      fallbackValue: <PaymentModel>[],
    );
  }

  /// Fetch customer reservations
  Future<void> fetchCustomerReservations(dynamic contactId) async {
    await _executeWithErrorHandling(
      LoadingKeys.reservations,
      () async {
        final apiService = ReservationApiService();
        reservations =
            await apiService.getCustomerReservations(contactId: contactId);
      },
      errorMessage: 'Failed to fetch reservations',
      fallbackValue: null,
    );
  }

  // Return-related data
  List<dynamic> contactReturns = [];

  /// Fetch contact returns (both customer and supplier returns)
  Future<void> fetchContactReturns(dynamic contactId) async {
    await _executeWithErrorHandling(
      'contact_returns',
      () async {
        // Import the service dynamically to avoid circular dependency
        final response = await ApiClient.get(
          '/api/v1/returns',
          query: {'contact_id': contactId.toString()},
        );

        if (response.statusCode == 200) {
          contactReturns = response.data['returns'] ?? [];
        } else {
          throw Exception('Failed to fetch contact returns');
        }
      },
      errorMessage: 'Failed to fetch contact returns',
      fallbackValue: <dynamic>[],
    );
  }

  /// Get total return amount for a contact
  double getTotalReturnAmount() {
    return contactReturns.fold(0.0, (sum, returnItem) {
      return sum + (returnItem['total_amount'] ?? 0.0);
    });
  }

  /// Get return count for a contact
  int getReturnCount() {
    return contactReturns.length;
  }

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

  // Utility methods
  void clearVendor() {
    selectedVendor = null;
    notifyListeners();
  }

  void clearPurchases() {
    vendorPurchases.clear();
    notifyListeners();
  }

  void clearPayments() {
    payments.clear();
    notifyListeners();
  }

  void clearOrders() {
    orders.clear();
    notifyListeners();
  }

  void clearReservations() {
    reservations.clear();
    notifyListeners();
  }

  void clearReturns() {
    contactReturns.clear();
    notifyListeners();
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
    contactReturns.clear();
    latestContact = null;
    selectedVendor = null;
    _loadingManager.clearAll();
    notifyListeners();
  }

  /// Get contact by ID from local cache
  ContactModel? getContactById(dynamic contactId) {
    try {
      return contacts.firstWhere((contact) => contact.id == contactId);
    } catch (e) {
      return null;
    }
  }

  /// Check if any operation is currently loading
  bool get hasAnyLoading => _loadingManager.hasAnyLoading;

  /// Get all loading states for debugging
  Map<String, bool> get loadingStates => _loadingManager.allStates;

  // Offline-specific utility methods

  /// Get contacts that need to be synced
  List<ContactModel> get contactsNeedingSync {
    return contacts.where((contact) => contact.needsSync).toList();
  }

  /// Check if there are unsynced changes
  bool hasUnsyncedChanges() {
    return contactsNeedingSync.isNotEmpty;
  }

  /// Sync contacts when online (called when connectivity is restored)
  Future<void> syncContactsWhenOnline() async {
    if (!_offlineService.connectivityService.isConnected) {
      return;
    }

    try {
      // Force sync
      await _offlineService.forceSync();
      // Refresh contacts after sync
      await fetchContacts();
    } catch (e) {
      ContactErrorHandler.handleApiError(e);
    }
  }

  /// Search contacts offline (for offline mode)
  Future<void> searchContactsOffline(String query, ContactType? type) async {
    if (query.isEmpty) {
      _updateFilteredLists();
      return;
    }

    try {
      final results = await _offlineService.databaseHelper
          .searchContactsOffline(query: query, type: type?.code);

      final searchResults =
          results.map((e) => ContactModel.fromSqliteMap(e)).toList();

      // Update filtered lists based on search results
      filteredContacts = ContactFilters.getCustomers(searchResults);
      filteredVendorContacts = ContactFilters.getVendors(searchResults);

      notifyListeners();
    } catch (e) {
      ContactErrorHandler.handleApiError(e);
    }
  }

  /// Get current offline status based on connectivity
  bool get isOfflineMode => !_offlineService.connectivityService.isConnected;

  /// Set offline mode (for testing and manual control)
  void setOfflineMode(bool offline) {
    // Note: This method exists for testing compatibility
    // In production, offline status is determined by actual connectivity
    // The connectivity service handles the real connectivity state
    notifyListeners();
  }
}
