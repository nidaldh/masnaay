# Payment Method System - Complete Documentation

## Table of Contents
1. [Overview](#overview)
2. [Architecture](#architecture)
3. [Backend Integration](#backend-integration)
4. [Frontend Implementation](#frontend-implementation)
5. [Payment Flow](#payment-flow)
6. [API Structure](#api-structure)
7. [Usage Examples](#usage-examples)
8. [Migration Guide](#migration-guide)
9. [Troubleshooting](#troubleshooting)

---

## Overview

The Payment Method System is a comprehensive solution that transforms the payment processing from hardcoded payment types (Cash, Checks) to a dynamic, store-specific payment method management system. This allows stores to:

- Define custom payment methods (e.g., "Bank Transfer", "Credit Card", "Mobile Payment")
- Support multiple payment methods per transaction
- Require transaction references for specific payment methods
- Track payments by method for detailed reporting
- Maintain backward compatibility with legacy payment structure

### Key Features

1. **Dynamic Payment Methods**: Payment methods are fetched from the backend API, not hardcoded
2. **Multiple Methods per Transaction**: Users can split a payment across multiple methods
3. **Transaction References**: Support for external transaction IDs (e.g., authorization codes)
4. **Store-Specific Methods**: Each store can have its own custom payment methods
5. **System Methods**: Built-in "Cash" and "Checks" methods available to all stores
6. **Backward Compatibility**: Legacy payment structure still works during migration

---

## Architecture

### System Components

```
┌─────────────────────────────────────────────────────────────┐
│                    Payment Method System                     │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  Backend (Laravel)              Frontend (Flutter)           │
│  ┌──────────────────┐          ┌──────────────────┐         │
│  │ PaymentMethod    │          │ PaymentMethod    │         │
│  │ Model            │◄─────────┤ Model            │         │
│  └──────────────────┘          └──────────────────┘         │
│           │                              │                    │
│  ┌──────────────────┐          ┌──────────────────┐         │
│  │ PaymentMethod    │          │ PaymentMethod    │         │
│  │ Controller      │◄─────────┤ Service          │         │
│  └──────────────────┘          └──────────────────┘         │
│           │                              │                    │
│  ┌──────────────────┐          ┌──────────────────┐         │
│  │ PaymentService   │          │ BasePayment      │         │
│  │                  │          │ Provider         │         │
│  └──────────────────┘          └──────────────────┘         │
│           │                              │                    │
│  ┌──────────────────┐          ┌──────────────────┐         │
│  │ CashTransactions │          │ Payment UI       │         │
│  │ (with method_id) │          │ Components       │         │
│  └──────────────────┘          └──────────────────┘         │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

### Data Flow

1. **Initialization**: App loads payment methods from API on provider creation
2. **Selection**: User selects payment method(s) and enters amounts
3. **Validation**: System validates required references and amounts
4. **Submission**: Payment details sent to backend in new `payments` array format
5. **Processing**: Backend processes each payment method and creates transactions
6. **Response**: Backend returns success/error with updated entity data

---

## Backend Integration

### Database Schema

#### `payment_methods` Table
```sql
- id (bigint, primary key)
- store_id (bigint, nullable) - NULL for system methods, set for custom
- name (string) - Display name (e.g., "Cash", "Bank Transfer")
- is_active (boolean) - Whether method is currently active
- requires_reference (boolean) - Whether transaction reference is required
- is_system (boolean) - Whether it's a system method (can't be deleted)
- created_at, updated_at (timestamps)
```

#### `cash_transactions` Table (Extended)
```sql
- payment_method_id (bigint, nullable, foreign key to payment_methods)
- transaction_reference (string, nullable) - External reference (auth code, etc.)
```

### API Endpoints

#### Get Available Payment Methods
```
GET /api/v1/payment-methods
Response: {
  "payment_methods": [
    {
      "id": 1,
      "store_id": null,
      "name": "Cash",
      "is_active": true,
      "requires_reference": false,
      "is_system": true
    },
    {
      "id": 2,
      "store_id": 5,
      "name": "Bank Transfer",
      "is_active": true,
      "requires_reference": true,
      "is_system": false
    }
  ]
}
```

#### Create Payment Method
```
POST /api/v1/payment-methods
Body: {
  "name": "Credit Card",
  "requires_reference": true,
  "is_active": true
}
Response: {
  "message": "Payment method created successfully",
  "payment_method": { ... }
}
```

#### Update Payment Method
```
PUT /api/v1/payment-methods/{id}
Body: {
  "name": "Updated Name",
  "requires_reference": false,
  "is_active": true
}
```

#### Delete Payment Method
```
DELETE /api/v1/payment-methods/{id}
Response: {
  "message": "Payment method deleted successfully"
}
```

### Payment Processing API

The backend accepts payment details in two formats:

#### New Structure (Preferred)
```json
{
  "payments": [
    {
      "payment_method_id": 1,
      "amount": 100.00,
      "transaction_reference": "AUTH123456",
      "new_checks": [...],  // If Checks method
      "receivable_check_ids": [...]  // If Checks method
    },
    {
      "payment_method_id": 3,
      "amount": 50.00,
      "transaction_reference": "TXN789"
    }
  ],
  "date": "2024-01-15T10:30:00Z",
  "note": "Payment note",
  "contact_credit": 0
}
```

#### Legacy Structure (Backward Compatible)
```json
{
  "cash": 100.00,
  "new_checks": [...],
  "receivable_check_ids": [...],
  "date": "2024-01-15T10:30:00Z",
  "note": "Payment note",
  "contact_credit": 0
}
```

---

## Frontend Implementation

### Core Models

#### PaymentMethodModel
**File:** `lib/models/payment_method_model.dart`

Represents a payment method from the backend.

```dart
class PaymentMethodModel {
  final int id;
  final int? storeId;  // null for system methods
  final String name;
  final bool isActive;
  final bool requiresReference;
  final bool isSystem;
  
  // Helper methods
  bool isCash()  // Check if this is Cash method
  bool isChecks()  // Check if this is Checks method
  bool canDelete()  // Check if method can be deleted
}
```

**Usage:**
```dart
final method = PaymentMethodModel.fromJson(jsonData);
if (method.isCash()) {
  // Handle cash payment
}
if (method.requiresReference) {
  // Show reference input field
}
```

### Services

#### PaymentMethodService
**File:** `lib/services/payment_method_service.dart`

Handles all API communication for payment methods.

**Methods:**
- `getAvailablePaymentMethods()` - Fetch all methods for current store
- `getById(int id)` - Get specific payment method
- `create({name, requiresReference, isActive})` - Create custom method
- `update(int id, {...})` - Update custom method
- `delete(int id)` - Delete custom method
- `getCashMethod(List<PaymentMethodModel>)` - Helper to find Cash method
- `getChecksMethod(List<PaymentMethodModel>)` - Helper to find Checks method

**Usage:**
```dart
// Load payment methods
final result = await PaymentMethodService.getAvailablePaymentMethods();
if (result.data != null) {
  final methods = result.data!;
  final cashMethod = PaymentMethodService.getCashMethod(methods);
}

// Create custom method
final createResult = await PaymentMethodService.create(
  name: "Bank Transfer",
  requiresReference: true,
  isActive: true,
);
```

### Providers

#### BasePaymentProvider
**File:** `lib/providers/payment/base_payment_provider.dart`

Base class for all payment providers with new payment method support.

**New Properties:**
```dart
List<PaymentMethodModel> availablePaymentMethods = [];
Map<int, num> paymentMethodAmounts = {};  // methodId -> amount
Map<int, String?> paymentMethodReferences = {};  // methodId -> reference
int? selectedPaymentMethodId;
bool isLoadingPaymentMethods = false;
```

**New Methods:**
```dart
// Load payment methods from API
Future<void> loadPaymentMethods()

// Select a payment method
void selectPaymentMethod(int methodId)

// Set amount for a payment method
void setPaymentMethodAmount(int methodId, num amount)

// Set reference for a payment method
void setPaymentMethodReference(int methodId, String? reference)

// Remove a payment method from transaction
void removePaymentMethod(int methodId)

// Get payment method by ID
PaymentMethodModel? getPaymentMethodById(int id)
```

**Updated Methods:**
```dart
// Now builds payments array structure
Map<String, dynamic> preparePaymentDetails({required bool useCredit})

// Updated to use payment method amounts
num get getPaymentMethodsTotal
num get paymentTotal
num get getCashAmount  // Backward compatible
```

**Initialization:**
Payment methods are automatically loaded when providers are created:
- `ContactPaymentProvider` - loads on construction
- `ExpensePaymentProvider` - loads on construction
- `ReservationProvider` - loads on construction
- `SalesProvider` - loads in main.dart provider initialization

### UI Components

#### MultiPaymentMethodWidget
**File:** `lib/widgets/payment/multi_payment_method_widget.dart`

Main widget for managing multiple payment methods in a transaction.

**Features:**
- Shows list of selected payment methods with amounts
- Allows adding new payment methods
- Displays total from all methods
- Handles removal of methods

**Usage:**
```dart
MultiPaymentMethodWidget(
  provider: paymentProvider,
)
```

#### PaymentMethodSelector
**File:** `lib/widgets/payment/payment_method_selector.dart`

Dropdown widget for selecting a payment method.

**Features:**
- Filters by active status
- Shows system vs custom methods
- Displays icons for each method type
- Handles selection callback

**Usage:**
```dart
PaymentMethodSelector(
  availableMethods: provider.availablePaymentMethods,
  selectedMethod: provider.selectedPaymentMethodId != null
      ? provider.getPaymentMethodById(provider.selectedPaymentMethodId!)
      : null,
  onMethodSelected: (method) {
    provider.selectPaymentMethod(method.id);
  },
)
```

#### PaymentMethodAmountInput
**File:** `lib/widgets/payment/payment_method_amount_input.dart`

Input widget for amount and optional reference for a payment method.

**Features:**
- Amount input field
- Conditional reference input (if `requiresReference == true`)
- Remove button
- Real-time validation

**Usage:**
```dart
PaymentMethodAmountInput(
  provider: paymentProvider,
  method: paymentMethod,
  currentAmount: provider.paymentMethodAmounts[method.id] ?? 0,
  currentReference: provider.paymentMethodReferences[method.id],
  onRemove: () => provider.removePaymentMethod(method.id),
)
```

### Payment Screens

#### Payment Methods List Screen
**File:** `lib/screens/payment_methods/payment_methods_list_screen.dart`

Screen for managing payment methods (CRUD operations).

**Features:**
- Lists all available payment methods
- Shows system vs custom methods
- Edit/delete actions for custom methods
- Toggle active/inactive status
- Search functionality
- Create new payment method button

**Route:** `/payment-methods`

#### Payment Method Form Screen
**File:** `lib/screens/payment_methods/payment_method_form_screen.dart`

Form for creating/editing custom payment methods.

**Fields:**
- Name (required, text input)
- Requires Reference (checkbox)
- Is Active (checkbox, default true)

**Route:** `/payment-methods/form?id={id}` (for edit) or `/payment-methods/form` (for create)

---

## Payment Flow

### Standard Payment Flow

1. **User initiates payment** (e.g., from sales, contact payment, expense payment)
2. **Provider loads payment methods** (automatically on initialization)
3. **User sees payment UI** with available payment methods
4. **User selects payment method(s)** and enters amounts
5. **If method requires reference**, user enters transaction reference
6. **User can add multiple methods** to split payment
7. **System validates** all required fields
8. **Payment details prepared** in new `payments` array format
9. **Submitted to backend** via API
10. **Backend processes** each payment method
11. **Cash transactions created** with `payment_method_id` and `transaction_reference`
12. **Success response** returned to frontend

### Example: Multiple Payment Methods

**Scenario:** Customer pays 500 SAR using:
- 300 SAR Cash
- 200 SAR Bank Transfer (with reference: "TXN123456")

**Frontend Flow:**
```dart
// 1. User selects Cash method and enters 300
provider.setPaymentMethodAmount(cashMethod.id, 300);

// 2. User selects Bank Transfer method and enters 200
provider.setPaymentMethodAmount(bankTransferMethod.id, 200);
provider.setPaymentMethodReference(bankTransferMethod.id, "TXN123456");

// 3. preparePaymentDetails() creates:
{
  "payments": [
    {
      "payment_method_id": 1,  // Cash
      "amount": 300.00
    },
    {
      "payment_method_id": 3,  // Bank Transfer
      "amount": 200.00,
      "transaction_reference": "TXN123456"
    }
  ],
  "date": "2024-01-15T10:30:00Z",
  "note": "Payment note"
}
```

**Backend Processing:**
1. Validates both payment methods are available for store
2. Validates Bank Transfer has required reference
3. Creates two cash transactions:
   - Transaction 1: amount=300, payment_method_id=1 (Cash)
   - Transaction 2: amount=200, payment_method_id=3 (Bank Transfer), transaction_reference="TXN123456"

### Example: Checks Payment

**Scenario:** Customer pays using a check

**Frontend Flow:**
```dart
// 1. User selects Checks method
provider.selectPaymentMethod(checksMethod.id);

// 2. User adds check details
provider.addCheck(CheckModel(...));

// 3. preparePaymentDetails() creates:
{
  "payments": [
    {
      "payment_method_id": 2,  // Checks
      "amount": 500.00,
      "new_checks": [
        {
          "check_number": "12345",
          "amount": 500.00,
          "type": "receivable",
          ...
        }
      ]
    }
  ]
}
```

---

## API Structure

### Request Format

#### New Payment Structure (Preferred)
```json
{
  "payments": [
    {
      "payment_method_id": 1,
      "amount": 100.00,
      "transaction_reference": "AUTH123",  // Optional, required if method.requires_reference
      "new_checks": [  // Only for Checks method
        {
          "check_number": "12345",
          "bank_id": 1,
          "amount": 100.00,
          "type": "receivable",  // or "payable"
          "due_date": "2024-02-15",
          "notes": "Check notes"
        }
      ],
      "receivable_check_ids": [1, 2]  // Only for Checks method, PAY direction
    }
  ],
  "date": "2024-01-15T10:30:00Z",
  "note": "Payment notes",
  "contact_credit": 0  // Optional, for using contact credit
}
```

#### Legacy Structure (Backward Compatible)
```json
{
  "cash": 100.00,
  "new_checks": [...],
  "receivable_check_ids": [...],
  "date": "2024-01-15T10:30:00Z",
  "note": "Payment notes",
  "contact_credit": 0
}
```

### Response Format

Backend returns standard response with updated entity:

```json
{
  "success": true,
  "paid_amount": 100.00,
  "message": "Payment processed successfully",
  "updated_entity": {
    "id": 123,
    "paid_amount": 100.00,
    "unpaid_amount": 0,
    ...
  }
}
```

---

## Usage Examples

### Example 1: Simple Cash Payment

```dart
// In a payment provider
final cashMethod = PaymentMethodService.getCashMethod(availablePaymentMethods);
if (cashMethod != null) {
  provider.setPaymentMethodAmount(cashMethod.id, 100.00);
}

// preparePaymentDetails() will create:
{
  "payments": [
    {
      "payment_method_id": 1,  // Cash ID
      "amount": 100.00
    }
  ],
  "date": "2024-01-15T10:30:00Z"
}
```

### Example 2: Payment with Reference

```dart
// User selects "Credit Card" method that requires reference
final creditCardMethod = availablePaymentMethods.firstWhere(
  (m) => m.name == "Credit Card"
);

provider.setPaymentMethodAmount(creditCardMethod.id, 250.00);
provider.setPaymentMethodReference(creditCardMethod.id, "AUTH789012");

// preparePaymentDetails() will create:
{
  "payments": [
    {
      "payment_method_id": 4,  // Credit Card ID
      "amount": 250.00,
      "transaction_reference": "AUTH789012"
    }
  ]
}
```

### Example 3: Multiple Payment Methods

```dart
// User splits payment across multiple methods
final cashMethod = PaymentMethodService.getCashMethod(availablePaymentMethods);
final bankTransfer = availablePaymentMethods.firstWhere(
  (m) => m.name == "Bank Transfer"
);

provider.setPaymentMethodAmount(cashMethod.id, 300.00);
provider.setPaymentMethodAmount(bankTransfer.id, 200.00);
provider.setPaymentMethodReference(bankTransfer.id, "TXN456789");

// preparePaymentDetails() will create:
{
  "payments": [
    {
      "payment_method_id": 1,
      "amount": 300.00
    },
    {
      "payment_method_id": 3,
      "amount": 200.00,
      "transaction_reference": "TXN456789"
    }
  ]
}
```

### Example 4: Using in Sales

```dart
// SalesProvider extends BasePaymentProvider
// Payment methods are automatically loaded

// User selects payment methods in UI
// MultiPaymentMethodWidget handles the UI

// When submitting order:
final paymentDetails = salesProvider.preparePaymentDetails(useCredit: true);
// This includes the payments array structure

final orderData = {
  "products": [...],
  "totalPrice": 500.00,
  "paymentDetails": paymentDetails,  // Contains payments array
  ...
};
```

### Example 5: Creating Custom Payment Method

```dart
// In PaymentMethodFormScreen
final result = await PaymentMethodService.create(
  name: "Mobile Payment",
  requiresReference: true,
  isActive: true,
);

if (result.data != null) {
  // Success - method created
  // Refresh payment methods list
}
```

---

## Migration Guide

### For Existing Code

The system maintains **full backward compatibility**. Existing code using the legacy structure will continue to work:

**Legacy Code (Still Works):**
```dart
paymentDetails['cash'] = 100.00;
paymentDetails['new_checks'] = [...];
```

**New Code (Preferred):**
```dart
provider.setPaymentMethodAmount(cashMethod.id, 100.00);
// preparePaymentDetails() automatically creates payments array
```

### Migration Steps

1. **No Immediate Action Required**: Legacy structure still works
2. **Gradual Migration**: Update code to use new structure when convenient
3. **Test Both Structures**: Ensure both work during transition
4. **Update UI Components**: Replace hardcoded payment inputs with `MultiPaymentMethodWidget`
5. **Remove Legacy Code**: Once fully migrated, remove legacy support (optional)

### Backward Compatibility

The `preparePaymentDetails()` method in `BasePaymentProvider` handles both:

```dart
// If new structure (payments array) exists, use it
if (payments.isNotEmpty) {
  paymentDetails['payments'] = payments;
} else {
  // Fall back to legacy structure
  paymentDetails['cash'] = getCashAmount;
  // ... legacy checks handling
}
```

---

## File Structure

### New Files Created

```
lib/
├── models/
│   └── payment_method_model.dart
├── services/
│   └── payment_method_service.dart
├── screens/
│   └── payment_methods/
│       ├── payment_methods_list_screen.dart
│       ├── payment_methods_list_layout.dart
│       └── payment_method_form_screen.dart
└── widgets/
    └── payment/
        ├── payment_method_selector.dart
        ├── payment_method_amount_input.dart
        └── multi_payment_method_widget.dart
```

### Modified Files

```
lib/
├── providers/
│   ├── payment/
│   │   ├── base_payment_provider.dart (major changes)
│   │   ├── contact_payment_provider.dart
│   │   └── expense_payment_provider.dart
│   ├── sales_provider.dart
│   ├── reservation_provider.dart
│   └── expense_provider.dart (critical changes)
├── widgets/
│   ├── common/
│   │   └── payment_widgets.dart
│   ├── payment/
│   │   ├── payment_method_widgets.dart
│   │   └── payment_components.dart
│   ├── sales/
│   │   ├── desktop/
│   │   │   └── payment_section.dart
│   │   └── confirm_bottom_sheet/
│   │       └── widgets/
│   │           └── partial_payment_input.dart
│   └── common/
│       └── payment_list_widget.dart
├── screens/
│   └── abstract/
│       ├── desktop_payment_layout.dart
│       └── mobile_payment_layout.dart
├── models/
│   └── vendor/
│       └── payment_model.dart
├── const/
│   ├── router.dart
│   └── app_paths.dart
├── widgets/
│   └── navigation/
│       └── navigation_items.dart
├── main.dart
└── assets/
    └── translations/
        ├── en/
        │   └── payments.json
        └── ar/
            └── payments.json
```

---

## Key Implementation Details

### Payment Method Loading

Payment methods are loaded automatically when payment providers are initialized:

```dart
// In BasePaymentProvider
BasePaymentProvider() {
  loadPaymentMethods();  // Async, doesn't block
}

// In concrete providers
ContactPaymentProvider(...) {
  // ... other initialization
  loadPaymentMethods();  // Loads payment methods
}
```

**Caching:** Payment methods are cached in the provider's `availablePaymentMethods` list. They are reloaded when:
- Provider is recreated
- User manually refreshes (in management screen)

### Payment Amount Calculation

The system calculates totals from multiple sources:

```dart
// Total from payment methods
num getPaymentMethodsTotal = paymentMethodAmounts.values.sum()

// Total from checks (existing logic)
num getChecksTotal = ...

// Contact credit (existing logic)
num contactCredit = ...

// Final total
num paymentTotal = getPaymentMethodsTotal + getChecksTotal + contactCredit
```

### Reference Validation

When a payment method requires a reference:

```dart
if (method.requiresReference) {
  // UI shows reference input field
  // Validation ensures reference is provided before submission
  if (paymentMethodReferences[methodId] == null || 
      paymentMethodReferences[methodId]!.isEmpty) {
    // Show error: "Reference is required for this payment method"
  }
}
```

### Checks Method Special Handling

The Checks payment method has special handling:

```dart
if (method.isChecks()) {
  // Include checks data in payment object
  payment['new_checks'] = [...];
  payment['receivable_check_ids'] = [...];
}
```

This allows checks to be processed as part of the payment method system while maintaining existing check functionality.

---

## Troubleshooting

### Payment Methods Not Loading

**Symptoms:** Payment methods list is empty, only legacy cash input shows

**Possible Causes:**
1. API endpoint not accessible
2. Network error
3. Backend not returning payment methods

**Solution:**
```dart
// Check provider's availablePaymentMethods
print(provider.availablePaymentMethods.length);

// Check loading state
print(provider.isLoadingPaymentMethods);

// Manually reload
await provider.loadPaymentMethods();
```

### Legacy Structure Still Being Used

**Symptoms:** Backend receives `cash` field instead of `payments` array

**Possible Causes:**
1. No payment methods selected
2. Payment method amounts map is empty
3. Provider not using new structure

**Solution:**
```dart
// Ensure payment methods are loaded
if (provider.availablePaymentMethods.isEmpty) {
  await provider.loadPaymentMethods();
}

// Set payment method amount (not just cash controller)
provider.setPaymentMethodAmount(cashMethod.id, amount);
```

### Reference Not Being Sent

**Symptoms:** Backend rejects payment with "reference required" error

**Possible Causes:**
1. Reference not set in provider
2. Reference input not connected to provider

**Solution:**
```dart
// Set reference when user enters it
provider.setPaymentMethodReference(methodId, referenceValue);

// Verify it's in payment details
final details = provider.preparePaymentDetails(useCredit: false);
print(details['payments']);  // Check if reference is included
```

### Payment Method Not Appearing in List

**Symptoms:** Created payment method doesn't show in selection

**Possible Causes:**
1. Method is inactive
2. Method belongs to different store
3. Provider hasn't reloaded methods

**Solution:**
```dart
// Reload payment methods after creating/updating
await provider.loadPaymentMethods();

// Check method is active
if (!method.isActive) {
  // Method won't appear in selector
}
```

### Multiple Payment Methods Not Working

**Symptoms:** Only one payment method is processed

**Possible Causes:**
1. Only one method amount set
2. UI not allowing multiple selections

**Solution:**
```dart
// Use MultiPaymentMethodWidget which supports multiple methods
// Ensure multiple amounts are set:
provider.setPaymentMethodAmount(method1.id, amount1);
provider.setPaymentMethodAmount(method2.id, amount2);

// Verify in preparePaymentDetails:
final details = provider.preparePaymentDetails(useCredit: false);
print(details['payments'].length);  // Should be > 1
```

---

## Best Practices

### 1. Always Load Payment Methods Early

```dart
// Good: Load in constructor
ContactPaymentProvider(...) {
  loadPaymentMethods();
}

// Bad: Load only when needed
void showPaymentUI() {
  await loadPaymentMethods();  // User waits
}
```

### 2. Handle Loading States

```dart
// Show loading indicator while methods load
if (provider.isLoadingPaymentMethods) {
  return CircularProgressIndicator();
}

// Show fallback if no methods
if (provider.availablePaymentMethods.isEmpty) {
  return Text('No payment methods available');
}
```

### 3. Validate References

```dart
// Always validate required references before submission
bool validatePayment() {
  for (var entry in provider.paymentMethodAmounts.entries) {
    final method = provider.getPaymentMethodById(entry.key);
    if (method?.requiresReference == true) {
      final reference = provider.paymentMethodReferences[entry.key];
      if (reference == null || reference.isEmpty) {
        // Show error
        return false;
      }
    }
  }
  return true;
}
```

### 4. Use Helper Methods

```dart
// Good: Use helper methods
final cashMethod = PaymentMethodService.getCashMethod(methods);

// Bad: Manual search
final cashMethod = methods.firstWhere((m) => m.name == "Cash");
```

### 5. Handle Errors Gracefully

```dart
// Always handle API errors
final result = await PaymentMethodService.getAvailablePaymentMethods();
if (result.error != null) {
  // Log error, show message, but don't crash
  // Fall back to default methods if needed
  debugPrint('Error loading payment methods: ${result.error!.message}');
}
```

---

## Testing Checklist

### Basic Functionality
- [ ] Payment methods load on app start
- [ ] Cash method appears and works
- [ ] Checks method appears (if enabled)
- [ ] Custom methods appear in list
- [ ] Can select payment method
- [ ] Can enter amount for method
- [ ] Reference input appears for methods that require it
- [ ] Can add multiple payment methods
- [ ] Can remove payment method
- [ ] Total calculates correctly
- [ ] Payment submits successfully

### Edge Cases
- [ ] No payment methods available (empty list)
- [ ] Payment method becomes inactive during transaction
- [ ] Network failure during payment method fetch
- [ ] Invalid payment method ID
- [ ] Missing required reference
- [ ] Backend returns error
- [ ] System method cannot be deleted
- [ ] System method cannot be edited

### Backward Compatibility
- [ ] Legacy cash payment still works
- [ ] Legacy checks payment still works
- [ ] Old transactions display correctly
- [ ] Migration path is smooth

### UI/UX
- [ ] Payment method selector is intuitive
- [ ] Reference input appears/disappears correctly
- [ ] Multiple methods display clearly
- [ ] Totals calculate correctly
- [ ] Validation messages are clear
- [ ] Loading states are shown
- [ ] Error messages are helpful

---

## Future Enhancements

### Potential Improvements

1. **Payment Method Icons**: Allow custom icons for payment methods
2. **Payment Method Fees**: Support transaction fees per method
3. **Payment Method Limits**: Set min/max amounts per method
4. **Payment Method Analytics**: Detailed reporting per method
5. **Payment Method Templates**: Save common payment combinations
6. **Offline Payment Methods**: Cache methods for offline use
7. **Payment Method Permissions**: Restrict methods by user role
8. **Payment Method Ordering**: Custom sort order for methods

---

## Support and Maintenance

### Common Issues

**Issue:** Payment methods not syncing between devices
**Solution:** Methods are store-specific and cached per device. Refresh if needed.

**Issue:** Custom method deleted but still appears
**Solution:** Check if method is in use (has transactions). Cannot delete if in use.

**Issue:** Reference validation failing
**Solution:** Ensure `requiresReference` is set correctly and reference is provided.

### Debugging

Enable debug logging:
```dart
// In BasePaymentProvider.loadPaymentMethods()
debugPrint('Loading payment methods...');
debugPrint('Available methods: ${availablePaymentMethods.length}');
debugPrint('Payment method amounts: $paymentMethodAmounts');
```

---

## Conclusion

The Payment Method System provides a flexible, scalable solution for managing payments in the application. It supports:

- Dynamic payment method configuration
- Multiple payment methods per transaction
- Transaction reference tracking
- Store-specific customization
- Backward compatibility
- Comprehensive management UI

The system is production-ready and maintains full backward compatibility with existing payment flows while providing a path forward for enhanced payment processing capabilities.
