/// Global application configuration
///
/// This class contains all feature flags and configuration options for the app.
/// Use this to control offline functionality and other features.
class AppConfig {
  // ==================== OFFLINE FEATURE CONTROL ====================

  /// Master switch for all offline functionality
  /// Set to false to disable all offline features and run in online-only mode
  static const bool offlineEnabled = false;

  // ==================== MODULE-SPECIFIC OFFLINE FLAGS ====================

  /// Enable offline functionality for product management
  /// Requires offlineEnabled to be true
  static const bool offlineProductsEnabled = false;

  /// Enable offline functionality for sales operations
  /// Requires offlineEnabled to be true
  static const bool offlineSalesEnabled = false;

  /// Enable offline functionality for contact management
  /// Requires offlineEnabled to be true
  static const bool offlineContactsEnabled = false;

  /// Enable offline functionality for inventory tracking
  /// Requires offlineEnabled to be true
  static const bool offlineInventoryEnabled = false;

  /// Enable offline functionality for expense management
  /// Requires offlineEnabled to be true
  static const bool offlineExpensesEnabled = false;

  // ==================== DEBUG AND DEVELOPMENT FLAGS ====================

  /// Enable debug logs for offline operations
  /// Should be false in production
  static const bool enableOfflineDebugLogs = false;

  /// Show offline status indicators in the UI
  /// Set to false to hide all offline indicators
  static const bool showOfflineIndicators = false;

  /// Enable verbose logging for sync operations
  /// Should be false in production
  static const bool enableSyncDebugLogs = false;

  // ==================== PERFORMANCE CONFIGURATION ====================

  /// Interval in minutes for automatic sync when connection is restored
  static const int offlineSyncIntervalMinutes = 5;

  /// Maximum number of operations to queue for offline sync
  static const int maxOfflineQueueSize = 1000;

  /// Timeout in seconds for network operations
  static const int networkTimeoutSeconds = 30;

  /// Maximum number of retry attempts for failed sync operations
  static const int maxSyncRetryAttempts = 3;

  // ==================== HELPER METHODS ====================

  /// Check if any offline feature is enabled
  /// Returns true if master flag is enabled AND at least one module is enabled
  static bool get isOfflineEnabled =>
      offlineEnabled &&
      (offlineProductsEnabled ||
          offlineSalesEnabled ||
          offlineContactsEnabled ||
          offlineInventoryEnabled ||
          offlineExpensesEnabled);

  /// Check if specific module offline feature is enabled
  ///
  /// [module] - The module name (products, sales, contacts, inventory, expenses)
  /// Returns true only if both master flag and module flag are enabled
  static bool isModuleOfflineEnabled(String module) {
    if (!offlineEnabled) return false;

    switch (module.toLowerCase()) {
      case 'products':
        return offlineProductsEnabled;
      case 'sales':
        return offlineSalesEnabled;
      case 'contacts':
        return offlineContactsEnabled;
      case 'inventory':
        return offlineInventoryEnabled;
      case 'expenses':
        return offlineExpensesEnabled;
      default:
        return false;
    }
  }

  /// Check if offline services should be initialized
  /// Returns true if master offline flag is enabled
  static bool get shouldInitializeOfflineServices => offlineEnabled;

  /// Check if offline indicators should be shown in the UI
  /// Returns true if both offline is enabled and show indicators flag is true
  static bool get shouldShowOfflineIndicators =>
      isOfflineEnabled && showOfflineIndicators;

  /// Check if debug logs should be enabled for a specific component
  ///
  /// [component] - The component type (offline, sync)
  /// Returns true if the specific debug flag is enabled
  static bool isDebugEnabled(String component) {
    switch (component.toLowerCase()) {
      case 'offline':
        return enableOfflineDebugLogs;
      case 'sync':
        return enableSyncDebugLogs;
      default:
        return false;
    }
  }

  // ==================== ENVIRONMENT CHECKS ====================

  /// Check if running in debug mode
  static bool get isDebugMode {
    bool debugMode = false;
    assert(debugMode = true);
    return debugMode;
  }

  /// Get current configuration summary for debugging
  static Map<String, dynamic> get configSummary => {
        'offlineEnabled': offlineEnabled,
        'offlineModules': {
          'products': offlineProductsEnabled,
          'sales': offlineSalesEnabled,
          'contacts': offlineContactsEnabled,
          'inventory': offlineInventoryEnabled,
          'expenses': offlineExpensesEnabled,
        },
        'debugFlags': {
          'offlineDebugLogs': enableOfflineDebugLogs,
          'syncDebugLogs': enableSyncDebugLogs,
          'showIndicators': showOfflineIndicators,
        },
        'performance': {
          'syncInterval': offlineSyncIntervalMinutes,
          'maxQueueSize': maxOfflineQueueSize,
          'networkTimeout': networkTimeoutSeconds,
          'maxRetryAttempts': maxSyncRetryAttempts,
        },
      };
}
