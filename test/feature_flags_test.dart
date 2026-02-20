import 'package:flutter_test/flutter_test.dart';
import 'package:mahaly/const/app_config.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';

/// Test suite for offline feature flags and configuration
void main() {
  group('AppConfig Tests', () {
    test('offline features should be disabled by default', () {
      expect(AppConfig.offlineEnabled, false,
          reason: 'Master offline flag should be disabled by default');
      expect(AppConfig.offlineProductsEnabled, false,
          reason: 'Products offline should be disabled by default');
      expect(AppConfig.offlineSalesEnabled, false,
          reason: 'Sales offline should be disabled by default');
      expect(AppConfig.offlineContactsEnabled, false,
          reason: 'Contacts offline should be disabled by default');
      expect(AppConfig.offlineInventoryEnabled, false,
          reason: 'Inventory offline should be disabled by default');
      expect(AppConfig.offlineExpensesEnabled, false,
          reason: 'Expenses offline should be disabled by default');
    });

    test('debug flags should be disabled by default', () {
      expect(AppConfig.enableOfflineDebugLogs, false,
          reason: 'Debug logs should be disabled by default');
      expect(AppConfig.showOfflineIndicators, false,
          reason: 'Offline indicators should be hidden by default');
      expect(AppConfig.enableSyncDebugLogs, false,
          reason: 'Sync debug logs should be disabled by default');
    });

    test('performance configuration should have sensible defaults', () {
      expect(AppConfig.offlineSyncIntervalMinutes, 5,
          reason: 'Sync interval should be 5 minutes');
      expect(AppConfig.maxOfflineQueueSize, 1000,
          reason: 'Max queue size should be 1000');
      expect(AppConfig.networkTimeoutSeconds, 30,
          reason: 'Network timeout should be 30 seconds');
      expect(AppConfig.maxSyncRetryAttempts, 3,
          reason: 'Max retry attempts should be 3');
    });

    test('isOfflineEnabled should return false when master flag is disabled',
        () {
      expect(AppConfig.isOfflineEnabled, false,
          reason: 'Should be false when master flag is disabled');
    });

    test(
        'isModuleOfflineEnabled should return false for all modules when disabled',
        () {
      expect(AppConfig.isModuleOfflineEnabled('products'), false);
      expect(AppConfig.isModuleOfflineEnabled('sales'), false);
      expect(AppConfig.isModuleOfflineEnabled('contacts'), false);
      expect(AppConfig.isModuleOfflineEnabled('inventory'), false);
      expect(AppConfig.isModuleOfflineEnabled('expenses'), false);
      expect(AppConfig.isModuleOfflineEnabled('unknown'), false);
    });

    test('shouldInitializeOfflineServices should return false when disabled',
        () {
      expect(AppConfig.shouldInitializeOfflineServices, false);
    });

    test('shouldShowOfflineIndicators should return false when disabled', () {
      expect(AppConfig.shouldShowOfflineIndicators, false);
    });

    test('isDebugEnabled should work correctly', () {
      expect(AppConfig.isDebugEnabled('offline'),
          AppConfig.enableOfflineDebugLogs);
      expect(AppConfig.isDebugEnabled('sync'), AppConfig.enableSyncDebugLogs);
      expect(AppConfig.isDebugEnabled('unknown'), false);
    });

    test('configSummary should contain all configuration values', () {
      final summary = AppConfig.configSummary;

      expect(summary, isA<Map<String, dynamic>>());
      expect(summary['offlineEnabled'], AppConfig.offlineEnabled);
      expect(summary['offlineModules'], isA<Map<String, dynamic>>());
      expect(summary['debugFlags'], isA<Map<String, dynamic>>());
      expect(summary['performance'], isA<Map<String, dynamic>>());
    });
  });

  group('OfflineFeatureHelper Tests', () {
    test('shouldUseOffline should respect disabled flags', () {
      expect(OfflineFeatureHelper.shouldUseOffline('products'), false);
      expect(OfflineFeatureHelper.shouldUseOffline('sales'), false);
      expect(OfflineFeatureHelper.shouldUseOffline('contacts'), false);
      expect(OfflineFeatureHelper.shouldUseOffline('inventory'), false);
      expect(OfflineFeatureHelper.shouldUseOffline('expenses'), false);
    });

    test('shouldUseOffline should respect forceOnline parameter', () {
      expect(
          OfflineFeatureHelper.shouldUseOffline('products', forceOnline: true),
          false);
      expect(OfflineFeatureHelper.shouldUseOffline('sales', forceOnline: true),
          false);
    });

    test('shouldInitializeOfflineServices should return false when disabled',
        () {
      expect(OfflineFeatureHelper.shouldInitializeOfflineServices(), false);
    });

    test('shouldShowOfflineIndicators should return false when disabled', () {
      expect(OfflineFeatureHelper.shouldShowOfflineIndicators(), false);
    });

    test('isModuleOfflineSupported should return false when disabled', () {
      expect(OfflineFeatureHelper.isModuleOfflineSupported('products'), false);
      expect(OfflineFeatureHelper.isModuleOfflineSupported('sales'), false);
      expect(OfflineFeatureHelper.isModuleOfflineSupported('contacts'), false);
    });

    test('shouldEnableDebugLogs should work correctly', () {
      expect(OfflineFeatureHelper.shouldEnableDebugLogs('offline'),
          AppConfig.enableOfflineDebugLogs);
      expect(OfflineFeatureHelper.shouldEnableDebugLogs('sync'),
          AppConfig.enableSyncDebugLogs);
      expect(OfflineFeatureHelper.shouldEnableDebugLogs('unknown'), false);
    });

    test('getOfflineDisabledMessage should return appropriate error messages',
        () {
      final message1 =
          OfflineFeatureHelper.getOfflineDisabledMessage('create product');
      expect(message1, contains('create product'));
      expect(message1, contains('internet connection'));
      expect(message1, contains('offline mode is currently disabled'));

      final message2 = OfflineFeatureHelper.getOfflineDisabledMessage('search',
          module: 'products');
      expect(message2, contains('search'));
      expect(message2, contains('products'));
      expect(message2, contains('offline mode is currently disabled'));
    });

    test('getNetworkErrorMessage should return appropriate messages', () {
      final message1 = OfflineFeatureHelper.getNetworkErrorMessage('fetch data',
          canUseOffline: false);
      expect(message1, contains('fetch data'));
      expect(message1, contains('internet connection'));

      final message2 = OfflineFeatureHelper.getNetworkErrorMessage('fetch data',
          canUseOffline: true);
      expect(message2, contains('fetch data'));
      expect(message2, contains('offline mode'));
    });

    test('getOfflineQueueMessage should return appropriate message', () {
      final message =
          OfflineFeatureHelper.getOfflineQueueMessage('Create order');
      expect(message, contains('Create order'));
      expect(message, contains('saved offline'));
      expect(message, contains('sync when connection is restored'));
    });

    test('validateOfflineRequirements should return validation errors', () {
      final requirements = OfflineFeatureHelper.validateOfflineRequirements();
      expect(requirements, isNotEmpty);
      expect(requirements, contains('Offline master flag is disabled'));
      expect(requirements, contains('No offline modules are enabled'));
    });

    test(
        'canInitializeOfflineServices should return false when requirements not met',
        () {
      expect(OfflineFeatureHelper.canInitializeOfflineServices(), false);
    });

    test('getOperationMode should return appropriate modes', () {
      // When offline not supported, should always return online only
      expect(
        OfflineFeatureHelper.getOperationMode('products', isConnected: true),
        OperationMode.onlineOnly,
      );
      expect(
        OfflineFeatureHelper.getOperationMode('products', isConnected: false),
        OperationMode.onlineOnly,
      );

      // Force online should always return online only
      expect(
        OfflineFeatureHelper.getOperationMode('products',
            isConnected: false, forceOnline: true),
        OperationMode.onlineOnly,
      );
    });

    test('getCurrentConfiguration should return current config', () {
      final config = OfflineFeatureHelper.getCurrentConfiguration();
      expect(config, isA<Map<String, dynamic>>());
      expect(config, equals(AppConfig.configSummary));
    });

    test('validateConfiguration should return warnings for production issues',
        () {
      final warnings = OfflineFeatureHelper.validateConfiguration();
      expect(warnings, isA<List<String>>());
      // In test mode, warnings should be empty since debug flags are disabled
    });
  });

  group('OperationMode Tests', () {
    test('OperationMode enum should have all expected values', () {
      expect(OperationMode.values, hasLength(4));
      expect(OperationMode.values, contains(OperationMode.onlineOnly));
      expect(OperationMode.values,
          contains(OperationMode.onlineWithOfflineFallback));
      expect(OperationMode.values, contains(OperationMode.offlineOnly));
      expect(OperationMode.values, contains(OperationMode.hybrid));
    });
  });

  group('Integration Tests', () {
    test('complete feature flag workflow should work correctly', () {
      // Test that all components work together when offline is disabled
      expect(AppConfig.offlineEnabled, false);
      expect(OfflineFeatureHelper.shouldInitializeOfflineServices(), false);
      expect(OfflineFeatureHelper.shouldUseOffline('products'), false);
      expect(OfflineFeatureHelper.shouldShowOfflineIndicators(), false);

      final errorMessage =
          OfflineFeatureHelper.getOfflineDisabledMessage('test operation');
      expect(errorMessage, contains('offline mode is currently disabled'));
    });

    test('debug logging should be consistent across components', () {
      final appConfigDebug = AppConfig.isDebugEnabled('offline');
      final helperDebug = OfflineFeatureHelper.shouldEnableDebugLogs('offline');
      expect(appConfigDebug, equals(helperDebug));
    });
  });
}
