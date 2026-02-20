# Offline Features Guide

This guide explains how to work with the offline features system in the Mahaly Stocktaking app. The system allows you to check if screens and actions are available when the app is offline.

## Table of Contents

1. [Overview](#overview)
2. [Architecture](#architecture)
3. [Adding New Offline Features](#adding-new-offline-features)
4. [Using the OfflinePermissionService](#using-the-offlinepermissionservice)
5. [Testing Offline Features](#testing-offline-features)
6. [Best Practices](#best-practices)
7. [Troubleshooting](#troubleshooting)

## Overview

The offline features system consists of:

- **`OfflineFeatures`** - Constants defining all offline-capable features
- **`OfflinePermissionService`** - Singleton service for checking offline availability
- **Integration with existing permission system** - Maps online permissions to offline features

## Architecture

### Components

1. **`lib/const/offline_features.dart`**
   - Contains all offline feature constants
   - Organized by module (product, order, customer, etc.)
   - Helper methods for feature management

2. **`lib/utils/offline_permission_service.dart`**
   - Singleton service for offline permission checks
   - Integrates with `PermissionProvider` and `OfflineService`
   - Provides utility methods for feature availability

3. **Initialization in `main.dart`**
   - Service is initialized after both `PermissionProvider` and `OfflineService` are ready
   - Handles errors gracefully without breaking app startup

### Flow

```
User Action → OfflinePermissionService → Check Permissions → Return Availability
```

## Adding New Offline Features

### Step 1: Add Feature Constants

Add new offline feature constants to `lib/const/offline_features.dart`:

```dart
// For a new module called "inventory"
static const String offlineInventoryView = "offline.inventory.view";
static const String offlineInventoryCreate = "offline.inventory.create";
static const String offlineInventoryEdit = "offline.inventory.edit";
static const String offlineInventoryDelete = "offline.inventory.delete";
```

### Step 2: Update Helper Methods

Add the new features to the helper methods:

```dart
// In getAllOfflineFeatures()
static List<String> getAllOfflineFeatures() {
  return [
    // ... existing features ...
    
    // Inventory offline features
    offlineInventoryView,
    offlineInventoryCreate,
    offlineInventoryEdit,
    offlineInventoryDelete,
  ];
}

// In getOfflineFeaturesForModule()
static List<String> getOfflineFeaturesForModule(String module) {
  switch (module.toLowerCase()) {
    // ... existing cases ...
    
    case 'inventory':
      return [
        offlineInventoryView,
        offlineInventoryCreate,
        offlineInventoryEdit,
        offlineInventoryDelete,
      ];
    
    default:
      return [];
  }
}

// In getOfflineFeatureForPermission()
static String getOfflineFeatureForPermission(String permissionKey) {
  final permissionMap = {
    // ... existing mappings ...
    
    // Inventory permissions
    'screen.inventory.list': offlineInventoryView,
    'screen.inventory.details': offlineInventoryView,
    'action.inventory.create': offlineInventoryCreate,
    'action.inventory.edit': offlineInventoryEdit,
    'action.inventory.delete': offlineInventoryDelete,
  };

  return permissionMap[permissionKey] ?? '';
}
```

### Step 3: Backend Integration

Ensure the backend API returns the new offline feature permissions for users who should have access to them.

## Using the OfflinePermissionService

### Basic Usage

```dart
// Get the singleton instance
final offlinePerms = OfflinePermissionService();

// Check if a specific offline feature is available
if (offlinePerms.hasOfflineFeature(OfflineFeatures.offlineProductCreate)) {
  // Show create product button
}

// Check if a screen is available offline based on online permission
if (offlinePerms.hasOfflinePermission(AppPermissions.screenProductList)) {
  // Show product list screen
}

// Check if feature is available in current state (online/offline)
if (offlinePerms.isFeatureAvailableInCurrentState(AppPermissions.actionProductCreate)) {
  // Enable create product action
}
```

### Advanced Usage

```dart
// Check multiple permissions
final permissions = [
  AppPermissions.screenProductList,
  AppPermissions.actionProductCreate,
];

if (offlinePerms.hasAnyOfflinePermission(permissions)) {
  // At least one permission is available offline
}

if (offlinePerms.hasAllOfflinePermissions(permissions)) {
  // All permissions are available offline
}

// Get availability status for multiple permissions
final status = offlinePerms.getOfflineAvailabilityStatus(permissions);
// Returns: {'screen.product.list': true, 'action.product.create': false}

// Check module availability
if (offlinePerms.isModuleAvailableOffline('product')) {
  // Product module has some offline capabilities
}

// Get all available offline features for a module
final availableFeatures = offlinePerms.getAvailableOfflineFeaturesForModule('product');
// Returns: ['offline.product.view', 'offline.product.create', ...]

// Get comprehensive status summary
final summary = offlinePerms.getOfflineStatusSummary();
// Returns detailed status including connectivity, available modules, etc.
```

### Common Patterns

#### 1. Conditional UI Rendering

```dart
class ProductListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final offlinePerms = OfflinePermissionService();
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Products'),
        actions: [
          // Show create button only if available
          if (offlinePerms.isFeatureAvailableInCurrentState(
            AppPermissions.actionProductCreate
          ))
            IconButton(
              icon: Icon(Icons.add),
              onPressed: () => _createProduct(),
            ),
        ],
      ),
      body: ProductListWidget(),
    );
  }
}
```

#### 2. Feature Availability Check

```dart
class ProductController {
  bool canCreateProduct() {
    final offlinePerms = OfflinePermissionService();
    return offlinePerms.isFeatureAvailableInCurrentState(
      AppPermissions.actionProductCreate
    );
  }

  bool canViewProducts() {
    final offlinePerms = OfflinePermissionService();
    return offlinePerms.isFeatureAvailableInCurrentState(
      AppPermissions.screenProductList
    );
  }
}
```

#### 3. Offline Indicator

```dart
Widget buildOfflineIndicator() {
  final offlinePerms = OfflinePermissionService();
  
  if (offlinePerms.isCurrentlyOffline && offlinePerms.isOfflineModeEnabled) {
    return Container(
      padding: EdgeInsets.all(8),
      color: Colors.orange,
      child: Row(
        children: [
          Icon(Icons.cloud_off, color: Colors.white),
          SizedBox(width: 8),
          Text('Working Offline', style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
  
  return SizedBox.shrink();
}
```

## Testing Offline Features

### Unit Tests

Create tests for the `OfflinePermissionService`:

```dart
// test/utils/offline_permission_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mahaly/utils/offline_permission_service.dart';
import 'package:mahaly/const/offline_features.dart';
import 'package:mahaly/const/app_permissions.dart';

void main() {
  group('OfflinePermissionService', () {
    late OfflinePermissionService service;
    late MockPermissionProvider mockPermissionProvider;
    late MockOfflineService mockOfflineService;

    setUp(() {
      service = OfflinePermissionService();
      mockPermissionProvider = MockPermissionProvider();
      mockOfflineService = MockOfflineService();
      
      // Reset service for each test
      service.reset();
    });

    test('should initialize successfully', () {
      // Arrange
      when(mockOfflineService.isInitialized).thenReturn(true);
      when(mockOfflineService.connectivityService.isConnected).thenReturn(true);
      when(mockPermissionProvider.hasPermission(any)).thenReturn(true);

      // Act
      service.initialize(mockPermissionProvider, mockOfflineService);

      // Assert
      expect(service.isInitialized, isTrue);
    });

    test('should check offline feature availability', () {
      // Arrange
      service.initialize(mockPermissionProvider, mockOfflineService);
      when(mockPermissionProvider.hasPermission(OfflineFeatures.offlineModeEnabled))
          .thenReturn(true);
      when(mockPermissionProvider.hasPermission(OfflineFeatures.offlineProductCreate))
          .thenReturn(true);

      // Act
      final result = service.hasOfflineFeature(OfflineFeatures.offlineProductCreate);

      // Assert
      expect(result, isTrue);
    });

    test('should check offline permission mapping', () {
      // Arrange
      service.initialize(mockPermissionProvider, mockOfflineService);
      when(mockPermissionProvider.hasPermission(any)).thenReturn(true);

      // Act
      final result = service.hasOfflinePermission(AppPermissions.actionProductCreate);

      // Assert
      expect(result, isTrue);
    });
  });
}
```

### Integration Tests

Test the complete flow:

```dart
// test/integration/offline_features_integration_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/utils/offline_permission_service.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/services/offline_service.dart';

void main() {
  group('Offline Features Integration', () {
    testWidgets('should show offline indicator when offline', (tester) async {
      // Arrange
      final permissionProvider = PermissionProvider();
      final offlineService = OfflineService();
      
      // Mock offline state
      // ... setup mocks ...

      // Act
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: permissionProvider),
            ChangeNotifierProvider.value(value: offlineService),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  // Initialize service
                  OfflinePermissionService().initialize(permissionProvider, offlineService);
                  
                  final service = OfflinePermissionService();
                  return Text(service.isCurrentlyOffline ? 'Offline' : 'Online');
                },
              ),
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Offline'), findsOneWidget);
    });
  });
}
```

### Manual Testing

1. **Test offline mode:**
   - Enable airplane mode or disconnect from network
   - Verify offline indicators appear
   - Test feature availability

2. **Test permission changes:**
   - Change user permissions in admin panel
   - Verify offline feature availability updates

3. **Test connectivity changes:**
   - Toggle network connectivity
   - Verify UI updates appropriately

## Best Practices

### 1. Always Check Current State

Use `isFeatureAvailableInCurrentState()` for most UI decisions:

```dart
// Good
if (offlinePerms.isFeatureAvailableInCurrentState(AppPermissions.actionProductCreate)) {
  // Show button
}

// Avoid
if (offlinePerms.hasOfflinePermission(AppPermissions.actionProductCreate)) {
  // This only checks offline availability
}
```

### 2. Handle Initialization Errors

Always handle cases where the service might not be initialized:

```dart
try {
  final offlinePerms = OfflinePermissionService();
  if (offlinePerms.hasOfflineFeature(OfflineFeatures.offlineProductCreate)) {
    // Use feature
  }
} catch (e) {
  // Service not initialized, fall back to online-only behavior
  if (permissionProvider.hasPermission(AppPermissions.actionProductCreate)) {
    // Show feature
  }
}
```

### 3. Use Module-Level Checks

For complex screens, check module availability:

```dart
final offlinePerms = OfflinePermissionService();
if (offlinePerms.isModuleAvailableOffline('product')) {
  // Show offline indicators for product module
}
```

### 4. Cache Results When Appropriate

For frequently accessed checks, consider caching:

```dart
class ProductScreen extends StatefulWidget {
  @override
  _ProductScreenState createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  bool? _canCreateProduct;
  
  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }
  
  void _checkPermissions() {
    final offlinePerms = OfflinePermissionService();
    _canCreateProduct = offlinePerms.isFeatureAvailableInCurrentState(
      AppPermissions.actionProductCreate
    );
  }
}
```

## Troubleshooting

### Common Issues

1. **Service not initialized error:**
   - Ensure `OfflinePermissionService().initialize()` is called after both providers are ready
   - Check that both `PermissionProvider` and `OfflineService` are properly initialized

2. **Offline features not working:**
   - Verify backend returns correct offline permissions
   - Check that `offline.mode.enabled` permission is granted
   - Ensure offline service is properly initialized

3. **UI not updating:**
   - Remember that `OfflinePermissionService` is a singleton, not a provider
   - Use `context.watch<PermissionProvider>()` to rebuild UI when permissions change
   - Consider using `context.watch<OfflineService>()` for connectivity changes

### Debug Information

Use the status summary for debugging:

```dart
final offlinePerms = OfflinePermissionService();
final summary = offlinePerms.getOfflineStatusSummary();
print('Offline Status: $summary');
```

This will show:

- Whether offline mode is enabled
- Current connectivity status
- Available modules
- Sync capabilities

### Logging

Enable debug logging to track service behavior:

```dart
if (kDebugMode) {
  print('OfflinePermissionService: Checking feature $featureName');
  print('OfflinePermissionService: Result $result');
}
```

## Conclusion

The offline features system provides a robust way to handle offline functionality while maintaining clean separation of concerns. By following this guide, you can effectively add, use, and test offline features in your application.

For additional support or questions, refer to the existing permission system documentation or contact the development team.
