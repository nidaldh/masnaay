import 'package:mahaly/models/contact_model.dart';

/// Utility class for filtering contacts
class ContactFilters {
  /// Apply name search filter to contacts
  static List<ContactModel> filterByName(
    List<ContactModel> contacts,
    String query,
  ) {
    if (query.isEmpty) return contacts;

    final searchLower = query.toLowerCase();
    return contacts
        .where((contact) => contact.name.toLowerCase().contains(searchLower))
        .toList();
  }

  /// Apply balance filter to contacts
  static List<ContactModel> filterByBalance(
    List<ContactModel> contacts,
    String filter,
  ) {
    switch (filter) {
      case 'debt':
        return contacts
            .where((contact) => contact.balanceType == BalanceType.debt)
            .toList();
      case 'no_debt':
        return contacts
            .where((contact) => contact.balanceType == BalanceType.credit)
            .toList();
      case 'all':
      default:
        return contacts;
    }
  }

  /// Apply vendor-specific balance filter
  static List<ContactModel> filterVendorsByBalance(
    List<ContactModel> vendors,
    String filter,
  ) {
    switch (filter) {
      case 'debt':
        return vendors.where((vendor) => vendor.hasDebit).toList();
      case 'no_debt':
        return vendors
            .where((vendor) => !vendor.hasDebit && vendor.balance != 0)
            .toList();
      case 'all':
      default:
        return vendors;
    }
  }

  /// Apply combined filters (name + balance)
  static List<ContactModel> applyFilters(
    List<ContactModel> contacts,
    String query,
    String filter, {
    bool isVendor = false,
  }) {
    var filtered = filterByName(contacts, query);

    if (isVendor) {
      filtered = filterVendorsByBalance(filtered, filter);
    } else {
      filtered = filterByBalance(filtered, filter);
    }

    return filtered;
  }

  /// Filter contacts by type
  static List<ContactModel> filterByType(
    List<ContactModel> contacts,
    ContactType type,
  ) {
    return contacts.where((contact) => contact.type == type).toList();
  }

  /// Get customers from contacts list
  static List<ContactModel> getCustomers(List<ContactModel> contacts) {
    return filterByType(contacts, ContactType.customer);
  }

  /// Get vendors from contacts list
  static List<ContactModel> getVendors(List<ContactModel> contacts) {
    return filterByType(contacts, ContactType.vendor);
  }
}
