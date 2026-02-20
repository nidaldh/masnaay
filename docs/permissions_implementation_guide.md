# Permissions Implementation Guide

## Overview

This document outlines how permissions are implemented and used throughout the Mahaly stocktaking application. The permission system provides granular access control for different features and actions based on user roles and store configurations.

## Architecture

### Core Components

1. **AppPermissions** (`lib/const/app_permissions.dart`)
   - Centralized permission key definitions
   - Organized by feature domains (products, sales, customers, etc.)
   - Follows consistent naming conventions

2. **PermissionProvider** (`lib/providers/permission_provider.dart`)
   - State management for permissions
   - Provides permission checking methods
   - Handles store-specific permission logic

3. **PermissionUtils** (`lib/utils/permission_utils.dart`)
   - Utility functions for permission validation
   - Handles store-specific permission gating
   - Provides domain-based permission checks

## Permission Key Structure

### Naming Conventions

- **Action Permissions**: `action{Feature}{Action}`
  - Example: `actionProductCreate`, `actionProductEdit`, `actionProductDelete`

- **Field Permissions**: `field{Feature}{Field}View`
  - Example: `fieldProductPriceView`, `fieldProductCostView`, `fieldProductQuantityView`

- **Feature Permissions**: `{feature}_{action}`
  - Example: `product_management`, `sales_management`, `customer_management`

### Domain Organization

```dart
// Product permissions
actionProductCreate
actionProductEdit
actionProductDelete
fieldProductPriceView
fieldProductCostView
fieldProductQuantityView

// Sales permissions
actionSalesCreate
actionSalesEdit
actionSalesDelete
fieldSalesPriceView

// Customer permissions
actionCustomerCreate
actionCustomerEdit
actionCustomerDelete
```

## Implementation Steps

### 1. Define Permission Keys

Add new permission keys to `AppPermissions` class:

```dart
class AppPermissions {
  // Product permissions
  static const String actionProductCreate = 'actionProductCreate';
  static const String actionProductEdit = 'actionProductEdit';
  static const String actionProductDelete = 'actionProductDelete';
  static const String fieldProductPriceView = 'fieldProductPriceView';
  static const String fieldProductCostView = 'fieldProductCostView';
  static const String fieldProductQuantityView = 'fieldProductQuantityView';
  
  // Add more permissions as needed...
}
```

### 2. Update PermissionUtils

Add domain checks for new features in `PermissionUtils`:

```dart
class PermissionUtils {
  static bool isFeatureAllowed(String permissionKey, {String? store}) {
    if (store == null) {
      // Check if feature is allowed when no store is selected
      if (permissionKey.contains('product_') ||
          permissionKey.contains('sales_') ||
          permissionKey.contains('customer_')) {
        return false;
      }
      return true;
    }
    
    // Store-specific permission logic
    return _checkStorePermissions(permissionKey, store);
  }
}
```

### 3. Screen-Level Access Control

Implement permission checks at the screen level:

```dart
class ProductFormScreen extends StatefulWidget {
  @override
  Widget build(BuildContext context) {
    final permissionProvider = context.read<PermissionProvider>();
    final canCreate = permissionProvider.hasPermission(AppPermissions.actionProductCreate);
    final canEdit = permissionProvider.hasPermission(AppPermissions.actionProductEdit);
    
    final hasAccess = widget.productId == null ? canCreate : canEdit;
    
    if (!hasAccess) {
      return _buildAccessDeniedScreen();
    }
    
    return _buildFormScreen();
  }
}
```

### 4. Field-Level Visibility

Control field visibility based on permissions:

```dart
class ProductPricingWidget extends StatelessWidget {
  final bool canViewPrice;
  final bool canViewCost;
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (canViewPrice)
          CustomizedInputField(
            labelText: 'salePrice'.tr(),
            controller: salePriceController,
          ),
        if (canViewCost)
          CustomizedInputField(
            labelText: 'costPrice'.tr(),
            controller: costPriceController,
          ),
      ],
    );
  }
}
```

### 5. Action-Level Permissions

Control action availability based on permissions:

```dart
class ProductActionsDropdown extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final permissionProvider = context.read<PermissionProvider>();
    final canDelete = permissionProvider.hasPermission(AppPermissions.actionProductDelete);
    
    return PopupMenuButton<String>(
      itemBuilder: (context) {
        final items = <PopupMenuEntry<String>>[];
        
        if (canDelete) {
          items.add(
            PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete),
                  Text('delete'.tr()),
                ],
              ),
            ),
          );
        }
        
        return items;
      },
    );
  }
}
```

## Best Practices

### 1. Permission Checking

- Always check permissions before showing UI elements
- Use `PermissionProvider.hasPermission()` for consistent checking
- Cache permission results when possible to avoid repeated checks

### 2. UI Implementation

- Use conditional rendering (`if` statements) for permission-based UI
- Provide clear feedback when access is denied
- Use existing translation keys for permission messages

### 3. Error Handling

- Show access denied screens for missing permissions
- Use consistent error messages across the app
- Provide helpful information about required permissions

### 4. Performance

- Check permissions once and store results
- Avoid checking permissions in build methods
- Use `Consumer` or `Selector` for reactive permission updates

## Common Patterns

### 1. Screen Access Guard

```dart
Widget _buildScreenWithPermissionCheck() {
  final hasAccess = permissionProvider.hasPermission(requiredPermission);
  
  if (!hasAccess) {
    return _buildAccessDeniedScreen();
  }
  
  return _buildMainScreen();
}
```

### 2. Field Visibility

```dart
Widget _buildConditionalField() {
  if (!canViewField) return const SizedBox.shrink();
  
  return CustomizedInputField(
    labelText: 'fieldLabel'.tr(),
    controller: fieldController,
  );
}
```

### 3. Action Availability

```dart
Widget _buildActionButton() {
  if (!canPerformAction) return const SizedBox.shrink();
  
  return ElevatedButton(
    onPressed: _performAction,
    child: Text('actionLabel'.tr()),
  );
}
```

## Testing Permissions

### 1. Unit Tests

```dart
test('should allow product creation when user has permission', () {
  final permissionProvider = PermissionProvider();
  permissionProvider.setPermissions([AppPermissions.actionProductCreate]);
  
  expect(permissionProvider.hasPermission(AppPermissions.actionProductCreate), true);
});
```

### 2. Widget Tests

```dart
testWidgets('should show access denied when user lacks permission', (tester) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => PermissionProvider(),
      child: ProductFormScreen(),
    ),
  );
  
  expect(find.text('accessDeniedTitle'.tr()), findsOneWidget);
});
```

## Troubleshooting

### Common Issues

1. **Permission not working**
   - Check if permission key is correctly defined in `AppPermissions`
   - Verify permission is being checked in the right place
   - Ensure `PermissionProvider` is properly initialized

2. **UI not updating**
   - Make sure to use `Consumer` or `Selector` for reactive updates
   - Check if permission state is being properly managed

3. **Performance issues**
   - Avoid checking permissions in build methods
   - Cache permission results when possible
   - Use `Selector` for specific permission changes

### Debug Tips

- Use `print()` statements to debug permission checks
- Check `PermissionProvider` state in debug mode
- Verify permission keys match exactly between definition and usage

## Migration Guide

When adding new permissions to existing features:

1. **Add permission keys** to `AppPermissions`
2. **Update PermissionUtils** if needed for new domains
3. **Add permission checks** to relevant screens/widgets
4. **Update tests** to cover new permission scenarios
5. **Test thoroughly** with different user roles

## Conclusion

The permission system provides a robust foundation for access control in the Mahaly application. By following these patterns and best practices, you can ensure consistent and secure permission handling throughout the app.

For questions or issues, refer to the existing permission implementations in the product form or contact the development team.
