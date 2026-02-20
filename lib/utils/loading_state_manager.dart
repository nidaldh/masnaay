/// Manages loading states for different operations
class LoadingStateManager {
  final Map<String, bool> _loadingStates = {};

  /// Set loading state for a specific operation
  void setLoading(String key, bool isLoading) {
    _loadingStates[key] = isLoading;
  }

  /// Check if a specific operation is loading
  bool isLoading(String key) {
    return _loadingStates[key] ?? false;
  }

  /// Get all loading states
  Map<String, bool> get allStates => Map.unmodifiable(_loadingStates);

  /// Clear all loading states
  void clearAll() {
    _loadingStates.clear();
  }

  /// Check if any operation is loading
  bool get hasAnyLoading => _loadingStates.values.any((isLoading) => isLoading);
}

/// Common loading operation keys
class LoadingKeys {
  static const String contacts = 'contacts';
  static const String contactDetails = 'contact_details';
  static const String vendors = 'vendors';
  static const String payments = 'payments';
  static const String vendorPayments = 'vendor_payments';
  static const String orders = 'orders';
  static const String purchases = 'purchases';
  static const String reservations = 'reservations';
  static const String saveContact = 'save_contact';
  static const String deleteContact = 'delete_contact';
  static const String visits = 'visits';
  static const String createVisit = 'create_visit';
  static const String deleteVisit = 'delete_visit';
}
