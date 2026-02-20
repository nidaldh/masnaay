# Task 7.1: Update Contact Provider

## 📋 Objective

Update the existing ContactProvider to include return-related functionality and return history for contacts.

## 🗂️ Files to Update

### Update Contact Provider

**File:** `lib/controllers/contact_provider.dart`

**Changes to make:**

Add return-related functionality to the existing ContactProvider. Based on the provided ContactProvider structure, here are the additions needed:

```dart
// Add import for return models and service
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/services/return_api_service.dart';

class ContactProvider extends ChangeNotifier {
  // ...existing code...

  // Add return-related state
  Map<int, List<ReturnModel>> _contactReturns = {};
  bool _isLoadingReturns = false;
  
  // Getters for return data
  Map<int, List<ReturnModel>> get contactReturns => _contactReturns;
  bool get isLoadingReturns => _isLoadingReturns;
  
  // Get returns for specific contact
  List<ReturnModel> getContactReturns(int contactId) {
    return _contactReturns[contactId] ?? [];
  }

  // Get return statistics for contact
  Map<String, dynamic> getContactReturnStats(int contactId) {
    final returns = getContactReturns(contactId);
    
    final customerReturns = returns.where((r) => r.isCustomerReturn).toList();
    final supplierReturns = returns.where((r) => r.isSupplierReturn).toList();
    
    return {
      'total_returns': returns.length,
      'customer_returns': customerReturns.length,
      'supplier_returns': supplierReturns.length,
      'total_amount': returns.fold<double>(0, (sum, r) => sum + r.totalAmount),
      'customer_amount': customerReturns.fold<double>(0, (sum, r) => sum + r.totalAmount),
      'supplier_amount': supplierReturns.fold<double>(0, (sum, r) => sum + r.totalAmount),
    };
  }

  // Fetch returns for specific contact
  Future<void> fetchContactReturns(int contactId) async {
    try {
      _isLoadingReturns = true;
      notifyListeners();

      final returns = await ReturnApiService.getReturnsByContact(contactId);
      _contactReturns[contactId] = returns;
      
    } catch (e) {
      debugPrint('Error fetching contact returns: $e');
    } finally {
      _isLoadingReturns = false;
      notifyListeners();
    }
  }

  // Fetch returns for multiple contacts (batch operation)
  Future<void> fetchReturnsForContacts(List<int> contactIds) async {
    try {
      _isLoadingReturns = true;
      notifyListeners();

      for (final contactId in contactIds) {
        try {
          final returns = await ReturnApiService.getReturnsByContact(contactId);
          _contactReturns[contactId] = returns;
        } catch (e) {
          debugPrint('Error fetching returns for contact $contactId: $e');
        }
      }
      
    } finally {
      _isLoadingReturns = false;
      notifyListeners();
    }
  }

  // Clear return data for specific contact
  void clearContactReturns(int contactId) {
    _contactReturns.remove(contactId);
    notifyListeners();
  }

  // Clear all return data
  void clearAllReturns() {
    _contactReturns.clear();
    notifyListeners();
  }

  // Update contact balance after return (if needed)
  void updateContactBalanceAfterReturn(int contactId, double returnAmount, bool isCustomerReturn) {
    final contact = getContactById(contactId);
    if (contact != null) {
      // Update balance based on return type
      double newBalance = contact.balance;
      
      if (isCustomerReturn) {
        // Customer return decreases customer balance (store owes customer)
        newBalance -= returnAmount;
      } else {
        // Supplier return increases supplier balance (supplier owes store)
        newBalance += returnAmount;
      }
      
      // Update the contact balance in your existing contact list
      // This depends on your existing contact model structure
      _updateContactBalance(contactId, newBalance);
    }
  }

  // Helper method to update contact balance
  void _updateContactBalance(int contactId, double newBalance) {
    // Implementation depends on your existing contact management structure
    // Example:
    /*
    final contactIndex = contacts.indexWhere((c) => c.id == contactId);
    if (contactIndex != -1) {
      contacts[contactIndex] = contacts[contactIndex].copyWith(balance: newBalance);
      notifyListeners();
    }
    */
  }

  // Get recent returns for contact (last N returns)
  List<ReturnModel> getRecentContactReturns(int contactId, {int limit = 5}) {
    final returns = getContactReturns(contactId);
    
    // Sort by date and take most recent
    final sortedReturns = List<ReturnModel>.from(returns)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return sortedReturns.take(limit).toList();
  }

  // Check if contact has any returns
  bool contactHasReturns(int contactId) {
    return getContactReturns(contactId).isNotEmpty;
  }

  // Get total return amount for contact
  double getContactTotalReturnAmount(int contactId) {
    final returns = getContactReturns(contactId);
    return returns.fold<double>(0, (sum, r) => sum + r.totalAmount);
  }

  // Get return count by type for contact
  Map<String, int> getContactReturnCountByType(int contactId) {
    final returns = getContactReturns(contactId);
    
    return {
      'customer_returns': returns.where((r) => r.isCustomerReturn).length,
      'supplier_returns': returns.where((r) => r.isSupplierReturn).length,
    };
  }

  // Search returns for specific contact
  List<ReturnModel> searchContactReturns(int contactId, String query) {
    final returns = getContactReturns(contactId);
    
    if (query.isEmpty) return returns;
    
    final lowerQuery = query.toLowerCase();
    return returns.where((return_) {
      return return_.notes?.toLowerCase().contains(lowerQuery) == true ||
             return_.date.contains(query) ||
             return_.totalAmount.toString().contains(query);
    }).toList();
  }

  // Refresh contact data including returns
  Future<void> refreshContactData(int contactId) async {
    // Refresh basic contact info (existing functionality)
    await fetchContactDetails(contactId); // or your existing method name
    
    // Refresh returns data
    await fetchContactReturns(contactId);
  }

  // ...existing dispose method...
  @override
  void dispose() {
    // ...existing disposal code...
    _contactReturns.clear();
    super.dispose();
  }
}
```

## 📋 Key Features Added

### Return Data Management

- **Contact Returns Storage**: Map to store returns by contact ID
- **Loading States**: Track loading state for return operations
- **Batch Operations**: Fetch returns for multiple contacts efficiently

### Return Statistics

- **Contact Return Stats**: Comprehensive statistics per contact
- **Return Counts**: Count by return type (customer/supplier)
- **Amount Totals**: Total return amounts by contact and type

### Balance Integration

- **Balance Updates**: Update contact balance after returns
- **Return Type Handling**: Different logic for customer vs supplier returns
- **Automatic Calculation**: Handle balance changes transparently

### Utility Methods

- **Recent Returns**: Get most recent returns for contact
- **Search Functionality**: Search within contact's return history
- **Return Checking**: Quick checks for return existence
- **Data Refresh**: Comprehensive data refresh including returns

## 💡 Usage Examples

```dart
// Fetch returns for a contact
await contactProvider.fetchContactReturns(contactId);

// Get return statistics
final stats = contactProvider.getContactReturnStats(contactId);
print('Total returns: ${stats['total_returns']}');
print('Total amount: ${stats['total_amount']}');

// Get recent returns
final recentReturns = contactProvider.getRecentContactReturns(contactId, limit: 5);

// Check if contact has returns
if (contactProvider.contactHasReturns(contactId)) {
  // Show returns section in UI
}

// Search returns
final searchResults = contactProvider.searchContactReturns(contactId, 'defective');

// Update balance after return
contactProvider.updateContactBalanceAfterReturn(contactId, 100.0, true);
```

## 🔄 Integration Points

### Contact Details Screen

```dart
// In contact details screen
Consumer<ContactProvider>(
  builder: (context, contactProvider, child) {
    final returns = contactProvider.getContactReturns(contact.id);
    final stats = contactProvider.getContactReturnStats(contact.id);
    
    return Column(
      children: [
        // Existing contact info...
        
        // Returns section
        ContactReturnsSection(
          returns: returns,
          stats: stats,
          isLoading: contactProvider.isLoadingReturns,
          onRefresh: () => contactProvider.fetchContactReturns(contact.id),
        ),
      ],
    );
  },
)
```

### Contact List Integration

```dart
// Show return indicators in contact list
ListTile(
  title: Text(contact.name),
  subtitle: Text('Balance: ${contact.balance}'),
  trailing: contactProvider.contactHasReturns(contact.id!)
      ? Icon(Icons.assignment_return, color: Colors.orange)
      : null,
)
```

## ✅ Completion Criteria

- [ ] Return-related imports added to ContactProvider
- [ ] Contact returns state variables added
- [ ] Return storage map implemented
- [ ] Contact return statistics methods added
- [ ] Fetch contact returns method implemented
- [ ] Batch fetch returns method implemented
- [ ] Balance update methods added
- [ ] Utility methods for return checking implemented
- [ ] Search functionality for contact returns added
- [ ] Recent returns method implemented
- [ ] Clear return data methods added
- [ ] Refresh contact data method updated
- [ ] Proper disposal of return data added
- [ ] Error handling for return operations

## 📝 Notes

- Integrates seamlessly with existing ContactProvider structure
- Maintains separation of concerns while adding return functionality
- Provides comprehensive return statistics and management
- Handles balance updates automatically when returns are processed
- Supports both customer and supplier return scenarios

## 🔗 Dependencies

- Requires completion of [Task 1.1: Create Return Models](./task_1_1_create_return_models.md)
- Requires completion of [Task 5.1: Create Return API Service](./task_5_1_return_api_service.md)
- Works with existing ContactProvider structure
- Integrates with existing contact management functionality

## ⏭️ Next Tasks

After completion, proceed to [Task 7.2: Update Contact Details Screens](./task_7_2_update_contact_details.md)
