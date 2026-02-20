# Offline Feature Flag Usage Guide

## Overview

The Mahaly Stocktaking App uses a comprehensive feature flag system to control offline functionality. This allows for easy enabling/disabling of offline features without code changes, ensuring smooth deployment and testing workflows.

## Configuration Location

All offline feature flags are centrally located in `lib/const/app_config.dart`.

## Available Feature Flags

### Master Control

- **`offlineEnabled`**: Master switch for all offline functionality
  - **Default**: `false`
  - **Description**: When `false`, all offline features are disabled regardless of module-specific flags
  - **Impact**: Controls service initialization and provider behavior

### Module-Specific Flags

- **`offlineProductsEnabled`**: Enable offline product management
  - **Default**: `false`
  - **Features**: Product listing, search, and caching
  - **Requires**: `offlineEnabled = true`

- **`offlineSalesEnabled`**: Enable offline sales operations
  - **Default**: `false`
  - **Features**: Sales creation, queue management, and sync
  - **Requires**: `offlineEnabled = true`

- **`offlineContactsEnabled`**: Enable offline contact management
  - **Default**: `false`
  - **Features**: Contact CRUD operations, search, and sync
  - **Requires**: `offlineEnabled = true`

- **`offlineInventoryEnabled`**: Enable offline inventory tracking
  - **Default**: `false`
  - **Features**: Stock level management and updates
  - **Requires**: `offlineEnabled = true`

- **`offlineExpensesEnabled`**: Enable offline expense management
  - **Default**: `false`
  - **Features**: Expense entry and tracking
  - **Requires**: `offlineEnabled = true`

### Debug and Development Flags

- **`enableOfflineDebugLogs`**: Enable debug logs for offline operations
  - **Default**: `false`
  - **Production**: Should always be `false`
  - **Development**: Set to `true` for detailed logging

- **`showOfflineIndicators`**: Show offline status indicators in the UI
  - **Default**: `false`
  - **Description**: Controls visibility of offline status widgets
  - **Requires**: `offlineEnabled = true`

- **`enableSyncDebugLogs`**: Enable verbose logging for sync operations
  - **Default**: `false`
  - **Production**: Should always be `false`
  - **Development**: Set to `true` for sync debugging

### Performance Configuration

- **`offlineSyncIntervalMinutes`**: Automatic sync interval (default: 5 minutes)
- **`maxOfflineQueueSize`**: Maximum offline operations queue size (default: 1000)
- **`networkTimeoutSeconds`**: Network request timeout (default: 30 seconds)
- **`maxSyncRetryAttempts`**: Maximum sync retry attempts (default: 3)

## How to Enable Offline Features

### Step 1: Enable Master Switch

```dart
// In lib/const/app_config.dart
static const bool offlineEnabled = true; // Change from false to true
```

### Step 2: Enable Specific Modules

```dart
// Enable the modules you want to support offline
static const bool offlineProductsEnabled = true;
static const bool offlineSalesEnabled = true;
static const bool offlineContactsEnabled = true;
static const bool offlineInventoryEnabled = false; // Keep disabled if not needed
static const bool offlineExpensesEnabled = false;  // Keep disabled if not needed
```

### Step 3: Configure UI Indicators (Optional)

```dart
// Show offline indicators in the UI
static const bool showOfflineIndicators = true;
```

### Step 4: Enable Debug Logs (Development Only)

```dart
// For development and testing
static const bool enableOfflineDebugLogs = true;
static const bool enableSyncDebugLogs = true;
```

## Testing Configuration

### Development Environment

```dart
// Recommended settings for development
static const bool offlineEnabled = true;
static const bool offlineProductsEnabled = true;
static const bool offlineSalesEnabled = true;
static const bool offlineContactsEnabled = true;
static const bool showOfflineIndicators = true;
static const bool enableOfflineDebugLogs = true;
static const bool enableSyncDebugLogs = true;
```

### Staging Environment

```dart
// Recommended settings for staging
static const bool offlineEnabled = true;
static const bool offlineProductsEnabled = true;
static const bool offlineSalesEnabled = true;
static const bool offlineContactsEnabled = true;
static const bool showOfflineIndicators = true;
static const bool enableOfflineDebugLogs = false; // Disable debug logs
static const bool enableSyncDebugLogs = false;
```

### Production Environment - Online Only

```dart
// Current production settings (offline disabled)
static const bool offlineEnabled = false; // Master switch OFF
static const bool offlineProductsEnabled = false;
static const bool offlineSalesEnabled = false;
static const bool offlineContactsEnabled = false;
static const bool showOfflineIndicators = false;
static const bool enableOfflineDebugLogs = false;
static const bool enableSyncDebugLogs = false;
```

### Production Environment - Offline Enabled

```dart
// Future production settings (when ready to enable offline)
static const bool offlineEnabled = true;
static const bool offlineProductsEnabled = true;
static const bool offlineSalesEnabled = true;
static const bool offlineContactsEnabled = true;
static const bool showOfflineIndicators = true;
static const bool enableOfflineDebugLogs = false; // Always false in production
static const bool enableSyncDebugLogs = false;    // Always false in production
```

## How It Works

### Service Initialization

- **Offline Disabled**: No offline services are initialized, app runs in online-only mode
- **Offline Enabled**: Offline services (database, connectivity monitoring, sync) are initialized

### Provider Behavior

- **Offline Disabled**: Providers always use API calls, show network errors when offline
- **Offline Enabled**: Providers use offline storage when disconnected, sync when connected

### UI Components

- **Offline Disabled**: No offline indicators are shown
- **Offline Enabled**: Offline status indicators appear when disconnected or syncing

### Error Handling

- **Offline Disabled**: Network errors show "Please check your internet connection"
- **Offline Enabled**: Network errors fall back to offline data with appropriate messaging

## Validation and Debugging

### Check Current Configuration

```dart
// Get current configuration summary
final config = OfflineFeatureHelper.getCurrentConfiguration();
print('Current config: $config');

// Check if offline is properly enabled
final isEnabled = OfflineFeatureHelper.shouldInitializeOfflineServices();
print('Offline services should initialize: $isEnabled');
```

### Validate Configuration

```dart
// Check for configuration issues
final warnings = OfflineFeatureHelper.validateConfiguration();
if (warnings.isNotEmpty) {
  print('Configuration warnings: $warnings');
}

// Check offline requirements
final requirements = OfflineFeatureHelper.validateOfflineRequirements();
if (requirements.isNotEmpty) {
  print('Missing requirements: $requirements');
}
```

### Debug Logging

When debug logs are enabled, you'll see output like:

```
[2024-01-01T12:00:00.000Z] [offline] products: load_from_db | 150 products loaded
[2024-01-01T12:00:01.000Z] [sync] queue_sync: started | 5 operations pending
[2024-01-01T12:00:02.000Z] [offline] sales: created_online | Sale created via API
```

## Migration Guide

### From Always-Online to Feature-Flag-Controlled

1. **Current State**: App always tries to use offline services
2. **After Implementation**: App respects feature flags
3. **Immediate Effect**: With flags disabled, app runs online-only
4. **Future Activation**: Change flags to enable offline features

### Rollback Strategy

If issues arise after enabling offline features:

1. Set `offlineEnabled = false` in `app_config.dart`
2. Restart the app
3. App will run in online-only mode
4. Investigate and fix issues
5. Re-enable when ready

## Testing Checklist

### Before Deployment

- [ ] Verify `offlineEnabled` is set correctly for environment
- [ ] Confirm debug flags are disabled in production
- [ ] Test app functionality with offline disabled
- [ ] Test app functionality with offline enabled (if applicable)
- [ ] Validate configuration warnings are resolved
- [ ] Ensure proper error messages are shown

### After Deployment

- [ ] Monitor app performance and stability
- [ ] Check error logs for configuration issues
- [ ] Verify offline features work as expected (if enabled)
- [ ] Confirm UI indicators behave correctly

## Best Practices

### Development

- Always enable debug logs during development
- Use offline indicators to understand app state
- Test both online and offline scenarios
- Regularly validate configuration

### Production

- Never enable debug logs in production
- Start with offline disabled for new deployments
- Monitor app stability before enabling offline features
- Have a rollback plan ready

### Configuration Management

- Use environment-specific configuration files if needed
- Document any configuration changes
- Review configuration before each deployment
- Keep configuration in version control

## Troubleshooting

### Common Issues

#### App crashes on startup

- **Cause**: Offline services initialization failure
- **Solution**: Check if offline services are properly implemented
- **Workaround**: Set `offlineEnabled = false` temporarily

#### Features not working offline

- **Cause**: Module-specific flags not enabled
- **Solution**: Enable the appropriate module flags
- **Check**: Verify `offlineEnabled = true` as well

#### No offline indicators showing

- **Cause**: `showOfflineIndicators = false`
- **Solution**: Set `showOfflineIndicators = true`
- **Requirement**: Also requires `offlineEnabled = true`

#### Debug logs not appearing

- **Cause**: Debug flags disabled
- **Solution**: Enable appropriate debug flags
- **Note**: Only enable in development/staging

### Support

For issues related to offline functionality configuration, check:

1. Current configuration with `OfflineFeatureHelper.getCurrentConfiguration()`
2. Validation warnings with `OfflineFeatureHelper.validateConfiguration()`
3. Requirements with `OfflineFeatureHelper.validateOfflineRequirements()`
4. App logs for feature flag related messages

---

**Note**: This feature flag system provides complete control over offline functionality, allowing for safe deployment and easy rollback if needed. Always test thoroughly in staging environments before production deployment.
