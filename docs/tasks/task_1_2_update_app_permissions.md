# Task 1.2: Update App Permissions

## 📋 Objective

Add return-related permissions to the app permissions system to control access to customer return and supplier return functionalities.

## 🗂️ Files to Update

### Update App Permissions

**File:** `lib/const/app_permissions.dart`

**Changes to make:**

Add the following permissions to the existing `AppPermissions` class:

```dart
// Add these constants to the AppPermissions class

// Customer Return Permissions
static const String actionCustomerReturnCreate = 'action.customer_return.create';
static const String actionCustomerReturnView = 'action.customer_return.view';
static const String actionCustomerReturnEdit = 'action.customer_return.edit';
static const String actionCustomerReturnDelete = 'action.customer_return.delete';

// Supplier Return Permissions  
static const String actionSupplierReturnCreate = 'action.supplier_return.create';
static const String actionSupplierReturnView = 'action.supplier_return.view';
static const String actionSupplierReturnEdit = 'action.supplier_return.edit';
static const String actionSupplierReturnDelete = 'action.supplier_return.delete';

// Return Screen Permissions
static const String screenReturnList = 'screen.return.list';
```

## 📝 Implementation Steps

1. **Locate the AppPermissions class** in `lib/const/app_permissions.dart`
2. **Find the appropriate section** where other action permissions are defined
3. **Add customer return permissions** following the existing naming pattern
4. **Add supplier return permissions** following the existing naming pattern  
5. **Add screen permission** for the return list screen

## 💡 Permission Usage Examples

These permissions will be used throughout the app like this:

```dart
// Check if user can create customer returns
if (hasPermission(AppPermissions.actionCustomerReturnCreate)) {
  // Show create customer return button
}

// Check if user can view return list
if (hasPermission(AppPermissions.screenReturnList)) {
  // Show returns menu item in navigation
}

// Check if user can edit supplier returns
if (hasPermission(AppPermissions.actionSupplierReturnEdit)) {
  // Show edit button for supplier returns
}
```

## ✅ Completion Criteria

- [ ] All customer return permissions added to AppPermissions class
- [ ] All supplier return permissions added to AppPermissions class  
- [ ] Screen permission for return list added
- [ ] Permissions follow existing naming conventions
- [ ] Permissions are properly categorized with comments
- [ ] No syntax errors in the updated file

## 📝 Notes

- Follow the existing permission naming pattern: `action.{module}.{operation}`
- Separate customer and supplier return permissions for granular access control
- The permissions will be integrated with the existing auth system
- Screen permissions control navigation access, action permissions control functionality

## 🔗 Dependencies

- Requires completion of [Task 1.1: Create Return Models](./task_1_1_create_return_models.md)

## ⏭️ Next Tasks

After completion, proceed to [Task 1.3: Update Router Configuration](./task_1_3_update_router.md)
