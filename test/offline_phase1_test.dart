import 'package:flutter_test/flutter_test.dart';
import 'package:mahaly/services/connectivity_service.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:mahaly/utils/database_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 1 Offline Infrastructure Tests', () {
    late DatabaseHelper databaseHelper;
    late ConnectivityService connectivityService;
    late OfflineService offlineService;

    setUp(() async {
      databaseHelper = DatabaseHelper();
      connectivityService = ConnectivityService();
      offlineService = OfflineService();
    });

    tearDown(() async {
      await databaseHelper.close();
      connectivityService.dispose();
      offlineService.dispose();
    });

    test('DatabaseHelper should initialize successfully', () async {
      // Test database initialization
      final db = await databaseHelper.database;
      expect(db, isNotNull);

      // Test database stats
      final stats = await databaseHelper.getDatabaseStats();
      expect(stats, isA<Map<String, int>>());
      expect(stats['products'], isNotNull);
      expect(stats['sync_status'], isNotNull);
      expect(stats['offline_queue'], isNotNull);
    });

    test('ConnectivityService should initialize successfully', () async {
      // Test connectivity service initialization
      await connectivityService.initialize();
      expect(connectivityService.isInitialized, isTrue);

      // Test connectivity info
      final info = await connectivityService.getConnectivityInfo();
      expect(info, isA<Map<String, dynamic>>());
      expect(info['isInitialized'], isTrue);
    });

    test('OfflineService should initialize successfully', () async {
      // Test offline service initialization
      await offlineService.initialize();
      expect(offlineService.isInitialized, isTrue);

      // Test sync stats
      final stats = await offlineService.getSyncStats();
      expect(stats, isA<Map<String, dynamic>>());
      expect(stats['isInitialized'], isTrue);
    });

    test('Database operations should work correctly', () async {
      // Test product operations
      final testProduct = {
        'product_id': 'test_123',
        'name': 'Test Product',
        'price': 10.0,
        'quantity': 5.0,
      };

      final insertResult =
          await databaseHelper.insertOrUpdateProduct(testProduct);
      expect(insertResult, greaterThan(0));

      final retrievedProduct = await databaseHelper.getProduct('test_123');
      expect(retrievedProduct, isNotNull);
      expect(retrievedProduct!['name'], 'Test Product');

      // Test sync status operations
      await databaseHelper.updateSyncStatus('product', 'test_123', 'synced');
      final syncStatus =
          await databaseHelper.getSyncStatus('product', 'test_123');
      expect(syncStatus, isNotNull);
      expect(syncStatus!['sync_status'], 'synced');
    });

    test('Offline queue operations should work correctly', () async {
      final testData = {'test': 'data'};

      // Test adding to queue
      final queueId = await offlineService.addToQueue(
        OperationType.create,
        'product',
        testData,
      );
      expect(queueId, greaterThan(0));

      // Test getting queue count
      final pendingCount = await offlineService.getPendingSyncCount();
      expect(pendingCount, greaterThan(0));
    });

    test('Services should integrate correctly', () async {
      await connectivityService.initialize();
      await offlineService.initialize();

      // Test that offline service has access to connectivity service
      expect(offlineService.connectivityService, equals(connectivityService));

      // Test that offline service has access to database helper
      expect(offlineService.databaseHelper, isNotNull);
    });
  });
}
