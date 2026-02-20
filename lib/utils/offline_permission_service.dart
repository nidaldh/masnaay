import 'package:flutter/foundation.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:mahaly/const/offline_features.dart';

class OfflinePermissionService {
  static final OfflinePermissionService _instance =
      OfflinePermissionService._internal();

  factory OfflinePermissionService() {
    return _instance;
  }

  OfflinePermissionService._internal();

  PermissionProvider? _permissionProvider;
  OfflineService? _offlineService;
  bool _isInitialized = false;

  /// Initialize the service with required dependencies
  void initialize(
      PermissionProvider permissionProvider, OfflineService offlineService) {
    if (_isInitialized) return;

    _permissionProvider = permissionProvider;
    _offlineService = offlineService;
    _isInitialized = true;

    if (kDebugMode) {
      print('OfflinePermissionService initialized successfully');
    }
  }

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Check if offline mode is enabled for the user
  bool get isOfflineModeEnabled {
    _checkInitialization();
    return _permissionProvider!
        .hasPermission(OfflineFeatures.offlineModeEnabled);
  }

  /// Check if offline service is available and initialized
  bool get isOfflineServiceAvailable {
    _checkInitialization();
    return _offlineService!.isInitialized;
  }

  /// Check if currently offline (no internet connection)
  bool get isCurrentlyOffline {
    _checkInitialization();
    return !_offlineService!.connectivityService.isConnected;
  }

  /// Check if a specific offline feature is available
  bool hasOfflineFeature(String offlineFeature) {
    _checkInitialization();

    // First check if offline mode is enabled
    if (!isOfflineModeEnabled) return false;

    // Check if offline service is available
    if (!isOfflineServiceAvailable) return false;

    // Check if user has the offline feature permission
    return _permissionProvider!.hasPermission(offlineFeature);
  }

  /// Check if a screen/feature is available in offline mode based on online permission
  bool hasOfflinePermission(String permissionKey) {
    _checkInitialization();

    // Get the corresponding offline feature
    final offlineFeature =
        OfflineFeatures.getOfflineFeatureForPermission(permissionKey);

    // If no offline feature exists for this permission, it's not available offline
    if (offlineFeature.isEmpty) return false;

    // Check if user has the offline feature
    return hasOfflineFeature(offlineFeature);
  }

  /// Check if a screen/feature is available (online or offline)
  bool isFeatureAvailable(String permissionKey) {
    _checkInitialization();

    // Check online permission first
    if (_permissionProvider!.hasPermission(permissionKey)) {
      return true;
    }

    // If not available online, check offline availability
    return hasOfflinePermission(permissionKey);
  }

  /// Check if a screen/feature is available in current connectivity state
  bool isFeatureAvailableInCurrentState(String permissionKey) {
    _checkInitialization();

    // If online, check regular permissions
    if (!isCurrentlyOffline) {
      return _permissionProvider!.hasPermission(permissionKey);
    }

    // If offline, check offline permissions
    return hasOfflinePermission(permissionKey);
  }

  /// Get the best available permission for current state
  String getBestPermissionForFeature(String permissionKey) {
    _checkInitialization();

    if (!isCurrentlyOffline) {
      return permissionKey; // Use regular permission when online
    }

    // When offline, return the offline version if available
    final offlineFeature =
        OfflineFeatures.getOfflineFeatureForPermission(permissionKey);
    return offlineFeature.isNotEmpty ? offlineFeature : permissionKey;
  }

  /// Check if sync is available
  bool get canSync {
    _checkInitialization();
    return isOfflineModeEnabled &&
        _permissionProvider!.hasPermission(OfflineFeatures.offlineSync) &&
        !isCurrentlyOffline;
  }

  /// Check if user can view sync status
  bool get canViewSyncStatus {
    _checkInitialization();
    return isOfflineModeEnabled &&
        _permissionProvider!.hasPermission(OfflineFeatures.offlineSyncView);
  }

  /// Check if user can view offline data
  bool get canViewOfflineData {
    _checkInitialization();
    return isOfflineModeEnabled &&
        _permissionProvider!.hasPermission(OfflineFeatures.offlineDataView);
  }

  /// Get offline availability status for multiple permissions
  Map<String, bool> getOfflineAvailabilityStatus(List<String> permissionKeys) {
    _checkInitialization();
    final Map<String, bool> status = {};

    for (final permission in permissionKeys) {
      status[permission] = hasOfflinePermission(permission);
    }

    return status;
  }

  /// Check if any of the given permissions are available offline
  bool hasAnyOfflinePermission(List<String> permissionKeys) {
    _checkInitialization();
    for (final permission in permissionKeys) {
      if (hasOfflinePermission(permission)) {
        return true;
      }
    }
    return false;
  }

  /// Check if all of the given permissions are available offline
  bool hasAllOfflinePermissions(List<String> permissionKeys) {
    _checkInitialization();
    for (final permission in permissionKeys) {
      if (!hasOfflinePermission(permission)) {
        return false;
      }
    }
    return true;
  }

  /// Get all available offline features for a module
  List<String> getAvailableOfflineFeaturesForModule(String module) {
    _checkInitialization();
    final allModuleFeatures =
        OfflineFeatures.getOfflineFeaturesForModule(module);
    return allModuleFeatures
        .where((feature) => hasOfflineFeature(feature))
        .toList();
  }

  /// Check if a module has any offline capabilities
  bool isModuleAvailableOffline(String module) {
    _checkInitialization();
    final moduleFeatures = OfflineFeatures.getOfflineFeaturesForModule(module);
    return moduleFeatures.any((feature) => hasOfflineFeature(feature));
  }

  /// Get offline status summary
  Map<String, dynamic> getOfflineStatusSummary() {
    _checkInitialization();
    return {
      'isOfflineModeEnabled': isOfflineModeEnabled,
      'isOfflineServiceAvailable': isOfflineServiceAvailable,
      'isCurrentlyOffline': isCurrentlyOffline,
      'canSync': canSync,
      'canViewSyncStatus': canViewSyncStatus,
      'canViewOfflineData': canViewOfflineData,
      'availableModules': [
        'product',
        'order',
        'customer',
        'vendor',
        'expense',
        'payment',
        'check',
        'purchase',
        'product_reservation',
        'product_transformation',
        'cash',
        'warehouse',
        'dashboard',
        'report',
      ].where((module) => isModuleAvailableOffline(module)).toList(),
    };
  }

  /// Check initialization and throw error if not initialized
  void _checkInitialization() {
    if (!_isInitialized ||
        _permissionProvider == null ||
        _offlineService == null) {
      throw Exception(
          'OfflinePermissionService not initialized. Call initialize() first.');
    }
  }

  /// Reset service (useful for testing)
  void reset() {
    _permissionProvider = null;
    _offlineService = null;
    _isInitialized = false;
  }
}
