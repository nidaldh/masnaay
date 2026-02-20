import '../const/app_config.dart';

/// Helper class for offline feature management and validation
///
/// This class provides centralized methods for checking offline feature availability,
/// generating appropriate error messages, and managing offline-related operations.
class OfflineFeatureHelper {
  // ==================== FEATURE AVAILABILITY CHECKS ====================

  /// Check if offline functionality should be used for a specific operation
  ///
  /// [module] - The module name (products, sales, contacts, inventory, expenses)
  /// [forceOnline] - Force online mode even if offline is available
  ///
  /// Returns true if offline should be used for this module and operation
  static bool shouldUseOffline(String module, {bool forceOnline = false}) {
    if (forceOnline) return false;
    return AppConfig.isModuleOfflineEnabled(module);
  }

  /// Check if offline services should be initialized during app startup
  ///
  /// Returns true if any offline functionality is enabled
  static bool shouldInitializeOfflineServices() {
    return AppConfig.shouldInitializeOfflineServices;
  }

  /// Check if offline indicators should be shown in the UI
  ///
  /// Returns true if offline features are enabled and indicators should be shown
  static bool shouldShowOfflineIndicators() {
    return AppConfig.shouldShowOfflineIndicators;
  }

  /// Check if a specific module supports offline operations
  ///
  /// [module] - The module name to check
  /// Returns true if the module has offline support enabled
  static bool isModuleOfflineSupported(String module) {
    return AppConfig.isModuleOfflineEnabled(module);
  }

  /// Check if debug logging should be enabled for a component
  ///
  /// [component] - The component name (offline, sync)
  /// Returns true if debug logging is enabled for this component
  static bool shouldEnableDebugLogs(String component) {
    return AppConfig.isDebugEnabled(component);
  }

  // ==================== ERROR MESSAGE GENERATION ====================

  /// Get appropriate error message for disabled offline features
  ///
  /// [operation] - The operation that was attempted (e.g., "create product")
  /// [module] - Optional module name for more specific messaging
  ///
  /// Returns a user-friendly error message
  static String getOfflineDisabledMessage(String operation, {String? module}) {
    final moduleText = module != null ? ' for $module' : '';
    return 'Unable to $operation$moduleText. This operation requires an internet connection. '
        'offline mode is currently disabled.';
  }

  /// Get error message for network connectivity issues
  ///
  /// [operation] - The operation that failed
  /// [canUseOffline] - Whether offline mode is available as fallback
  ///
  /// Returns appropriate error message based on offline availability
  static String getNetworkErrorMessage(String operation,
      {bool canUseOffline = false}) {
    if (canUseOffline) {
      return 'Network connection failed for $operation. Switching to offline mode.';
    } else {
      return 'Unable to $operation. Please check your internet connection.';
    }
  }

  /// Get message for offline queue operations
  ///
  /// [operation] - The operation that was queued
  /// Returns message indicating operation will sync later
  static String getOfflineQueueMessage(String operation) {
    return '$operation has been saved offline and will sync when connection is restored.';
  }

  // ==================== SERVICE INITIALIZATION ====================

  /// Validate offline service initialization requirements
  ///
  /// Returns list of missing requirements or empty list if all requirements met
  static List<String> validateOfflineRequirements() {
    final requirements = <String>[];

    if (!AppConfig.offlineEnabled) {
      requirements.add('Offline master flag is disabled');
    }

    if (!AppConfig.isOfflineEnabled) {
      requirements.add('No offline modules are enabled');
    }

    return requirements;
  }

  /// Check if offline services initialization should proceed
  ///
  /// Returns true if all requirements are met for offline services
  static bool canInitializeOfflineServices() {
    return validateOfflineRequirements().isEmpty;
  }

  // ==================== OPERATION ROUTING ====================

  /// Determine the appropriate operation mode for a given context
  ///
  /// [module] - The module requesting the operation
  /// [isConnected] - Current connectivity status
  /// [forceOnline] - Force online mode regardless of other factors
  ///
  /// Returns the recommended operation mode
  static OperationMode getOperationMode(
    String module, {
    required bool isConnected,
    bool forceOnline = false,
  }) {
    // Force online mode takes precedence
    if (forceOnline) {
      return OperationMode.onlineOnly;
    }

    // If offline is not supported for this module, use online only
    if (!shouldUseOffline(module)) {
      return OperationMode.onlineOnly;
    }

    // If connected, prefer online with offline fallback
    if (isConnected) {
      return OperationMode.onlineWithOfflineFallback;
    }

    // If not connected but offline is supported, use offline
    return OperationMode.offlineOnly;
  }

  // ==================== LOGGING HELPERS ====================

  /// Log debug message if debug logging is enabled for the component
  ///
  /// [component] - The component generating the log
  /// [message] - The message to log
  /// [data] - Optional additional data to log
  static void debugLog(String component, String message,
      [Map<String, dynamic>? data]) {
    if (shouldEnableDebugLogs(component)) {
      final timestamp = DateTime.now().toIso8601String();
      final dataString = data != null ? ' | Data: $data' : '';
      print('[$timestamp] [$component] $message$dataString');
    }
  }

  /// Log offline operation for debugging
  ///
  /// [module] - The module performing the operation
  /// [operation] - The operation being performed
  /// [details] - Additional operation details
  static void logOfflineOperation(String module, String operation,
      [String? details]) {
    if (shouldEnableDebugLogs('offline')) {
      final detailsString = details != null ? ' | $details' : '';
      debugLog('offline', '$module: $operation$detailsString');
    }
  }

  /// Log sync operation for debugging
  ///
  /// [operation] - The sync operation being performed
  /// [status] - The status of the operation
  /// [details] - Additional sync details
  static void logSyncOperation(String operation, String status,
      [String? details]) {
    if (shouldEnableDebugLogs('sync')) {
      final detailsString = details != null ? ' | $details' : '';
      debugLog('sync', '$operation: $status$detailsString');
    }
  }

  // ==================== CONFIGURATION HELPERS ====================

  /// Get current feature configuration for debugging
  ///
  /// Returns a map with current feature flag states
  static Map<String, dynamic> getCurrentConfiguration() {
    return AppConfig.configSummary;
  }

  /// Validate current configuration for potential issues
  ///
  /// Returns list of configuration warnings or empty list if no issues
  static List<String> validateConfiguration() {
    final warnings = <String>[];

    // Check for debug flags in production
    if (!AppConfig.isDebugMode) {
      if (AppConfig.enableOfflineDebugLogs) {
        warnings.add('Offline debug logs are enabled in production');
      }
      if (AppConfig.enableSyncDebugLogs) {
        warnings.add('Sync debug logs are enabled in production');
      }
    }

    // Check for potential performance issues
    if (AppConfig.maxOfflineQueueSize > 5000) {
      warnings.add(
          'Offline queue size is very large (${AppConfig.maxOfflineQueueSize})');
    }

    if (AppConfig.offlineSyncIntervalMinutes < 1) {
      warnings.add(
          'Sync interval is very frequent (${AppConfig.offlineSyncIntervalMinutes} minutes)');
    }

    return warnings;
  }
}

/// Enum representing different operation modes for offline/online operations
enum OperationMode {
  /// Use online API only, fail if not available
  onlineOnly,

  /// Prefer online API, fallback to offline if network fails
  onlineWithOfflineFallback,

  /// Use offline storage only
  offlineOnly,

  /// Use both online and offline (sync mode)
  hybrid,
}
