import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/api_uris.dart';
import 'package:mahaly/services/connectivity_service.dart';
import 'package:mahaly/utils/database_helper.dart';
import 'package:mahaly/models/response/product/product_list_response_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/logger.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';

/// Sync status enum for tracking entity sync states
enum SyncStatus {
  synced,
  pending,
  failed,
  inProgress,
}

/// Operation types for offline queue
enum OperationType {
  create,
  update,
  delete,
  sync,
}

/// Offline service for managing offline functionality
/// Integrates database helper and connectivity service
class OfflineService extends ChangeNotifier {
  static final OfflineService _instance = OfflineService._internal();

  factory OfflineService() {
    return _instance;
  }

  OfflineService._internal();

  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final ConnectivityService _connectivityService = ConnectivityService();

  bool _isInitialized = false;
  bool _isSyncing = false;
  Timer? _syncTimer;
  final List<String> _syncErrors = [];

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Check if currently syncing
  bool get isSyncing => _isSyncing;

  /// Get connectivity service
  ConnectivityService get connectivityService => _connectivityService;

  /// Get database helper
  DatabaseHelper get databaseHelper => _databaseHelper;

  /// Get sync errors
  List<String> get syncErrors => List.unmodifiable(_syncErrors);

  /// Check if there are pending sync operations
  bool get hasPendingSync => _syncErrors.isNotEmpty;

  /// Initialize offline service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize connectivity service first
      await _connectivityService.initialize();

      // Initialize database helper
      await _databaseHelper.database;

      // Start periodic sync check
      _startPeriodicSync();

      // Listen to connectivity changes for auto-sync
      _connectivityService.addListener(_onConnectivityChanged);

      _isInitialized = true;

      if (kDebugMode) {
        Logger.info('OfflineService initialized successfully', 'offline');
      }
    } catch (e) {
      if (kDebugMode) {
        Logger.error('Error initializing OfflineService', 'offline', e);
      }
      rethrow;
    }
  }

  /// Handle connectivity changes
  void _onConnectivityChanged() {
    if (_connectivityService.isConnected && !_isSyncing) {
      // Auto-sync when connection is restored
      _scheduleSync();
    }
  }

  /// Start periodic sync check
  void _startPeriodicSync() {
    // Check for sync every 5 minutes when online
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (_connectivityService.isConnected && !_isSyncing) {
        _scheduleSync();
      }
    });
  }

  /// Schedule a sync operation
  void _scheduleSync() {
    if (_isSyncing) return;

    // Use microtask to avoid blocking the UI
    Future.microtask(() => _performSync());
  }

  /// Perform sync operation
  Future<void> _performSync() async {
    if (_isSyncing || !_connectivityService.isConnected) return;

    _isSyncing = true;
    notifyListeners();

    try {
      if (kDebugMode) {
        Logger.info('Starting sync operation...', 'offline');
      }

      // Get pending queue items
      final queueItems = await _databaseHelper.getOfflineQueue();

      if (queueItems.isEmpty) {
        if (kDebugMode) {
          Logger.info('No pending sync operations', 'offline');
        }
        return;
      }

      // Process queue items
      for (final item in queueItems) {
        try {
          await _processQueueItem(item);
        } catch (e) {
          // Log error but continue with other items
          _syncErrors.add('Item sync failed: $e');
          if (kDebugMode) {
            Logger.error('Failed to process queue item', 'offline', e);
          }
        }
      }

      // Clear sync errors on successful sync
      _syncErrors.clear();

      if (kDebugMode) {
        Logger.info('Sync completed successfully', 'offline');
      }
    } catch (e, s) {
      _syncErrors.add('Sync failed: $e');
      if (kDebugMode) {
        Logger.error('Sync error', 'offline', e, s);
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Process individual queue item
  Future<void> _processQueueItem(Map<String, dynamic> item) async {
    final queueId = item['id'] as int;
    final operationType = item['operation_type'];
    final entityType = item['entity_type'] as String;
    final retryCount = item['retry_count'] as int;

    try {
      if (entityType == 'sales') {
        // Handle sales sync
        final entityDataRaw = item['entity_data'];
        dynamic entityData;
        if (entityDataRaw is String) {
          try {
            entityData = jsonDecode(entityDataRaw);
          } catch (e, s) {
            Logger.error('Invalid JSON in offline queue', 'offline', null, s);
            // Don't delete! mark as error via rethrow
            throw const FormatException('Invalid JSON data');
          }
        } else {
          entityData = entityDataRaw;
        }
        await ApiClient.post(ApiUris.sales, entityData);
        // Mark as synced
        await _databaseHelper.updateSyncStatus(
            entityType, 'temp_id', SyncStatus.synced.name);
        await _databaseHelper.removeFromOfflineQueue(queueId);
        // Optionally update inventory or handle reconciliation here
      } else if (entityType == 'contacts') {
        // Handle contacts sync (following same pattern as sales)
        final entityDataRaw = item['entity_data'];
        dynamic entityData;
        if (entityDataRaw is String) {
          try {
            entityData = jsonDecode(entityDataRaw);
          } catch (e, s) {
            Logger.error('Invalid JSON in offline queue', 'offline', null, s);
            // Don't delete! mark as error via rethrow
            throw const FormatException('Invalid JSON data');
          }
        } else {
          entityData = entityDataRaw;
        }

        // Post to contacts API
        final contactId = entityData['id'] ?? entityData['local_id'];
        if (operationType == 'create') {
          await ApiClient.post('/api/v1/contacts', entityData);
        } else if (operationType == 'update') {
          await ApiClient.put('/api/v1/contacts/$contactId', entityData);
        } else if (operationType == 'delete') {
          await ApiClient.delete('/api/v1/contacts/$contactId');
        }

        // Mark as synced
        await _databaseHelper.updateSyncStatus(
            entityType, contactId.toString(), SyncStatus.synced.name);
        await _databaseHelper.removeFromOfflineQueue(queueId);
      } else if (entityType == 'expense') {
        // Check if expense offline features are enabled
        if (!OfflineFeatureHelper.shouldUseOffline('expenses')) {
          if (kDebugMode) {
            Logger.info(
                'Skipping expense queue item - offline expenses disabled',
                'offline');
          }
          await _databaseHelper.removeFromOfflineQueue(queueId);
          return;
        }

        // Handle expense sync (following same pattern as contacts)
        final entityDataRaw = item['entity_data'];
        dynamic entityData;
        if (entityDataRaw is String) {
          try {
            entityData = jsonDecode(entityDataRaw);
          } catch (e, s) {
            Logger.error('Invalid JSON in offline queue', 'offline', null, s);
            // Don't delete! mark as error via rethrow
            throw const FormatException('Invalid JSON data');
          }
        } else {
          entityData = entityDataRaw;
        }

        // Post to expenses API
        final expenseId = entityData['id'] ?? entityData['local_id'];
        if (operationType == 'create') {
          final response = await ApiClient.post('/api/v1/expenses', entityData);
          // Update local expense with server ID if successful
          if (response.statusCode == 200 || response.statusCode == 201) {
            final serverExpenseId = response.data['id'];
            await _databaseHelper.updateExpenseSyncStatus(
              entityData['local_id'],
              'synced',
              needsSync: false,
              lastSyncedAt: DateTime.now().toIso8601String(),
              serverId: serverExpenseId,
            );
          }
        } else if (operationType == 'update') {
          await ApiClient.put('/api/v1/expenses/$expenseId', entityData);
        } else if (operationType == 'delete') {
          await ApiClient.delete('/api/v1/expenses/$expenseId');
        }

        // Mark as synced
        await _databaseHelper.updateSyncStatus(
            entityType, expenseId.toString(), SyncStatus.synced.name);
        await _databaseHelper.removeFromOfflineQueue(queueId);
      } else {
        if (kDebugMode) {
          Logger.debug(
              'Processing queue item: $operationType $entityType', 'offline');
        }
        // Simulate sync operation
        await Future.delayed(const Duration(milliseconds: 100));
        // Mark as synced
        await _databaseHelper.updateSyncStatus(
            entityType, 'temp_id', SyncStatus.synced.name);
        // Remove from queue
        await _databaseHelper.removeFromOfflineQueue(queueId);
      }
    } catch (e) {
      // Update retry count
      final newRetryCount = retryCount + 1;
      await _databaseHelper.updateQueueRetryCount(queueId, newRetryCount,
          errorMessage: e.toString());
      // If too many retries, mark as failed
      if (newRetryCount >= 3) {
        await _databaseHelper.updateSyncStatus(
            entityType, 'temp_id', SyncStatus.failed.name,
            errorMessage: e.toString());
      }
      rethrow;
    }
  }

  /// Add operation to offline queue
  Future<int> addToQueue(OperationType operationType, String entityType,
      Map<String, dynamic> entityData,
      {int priority = 0}) async {
    try {
      final queueId = await _databaseHelper.addToOfflineQueue(
        operationType.name,
        entityType,
        entityData,
        priority: priority,
      );

      // Update sync status
      await _databaseHelper.updateSyncStatus(
          entityType, 'temp_id', SyncStatus.pending.name);

      // Schedule sync if connected
      if (_connectivityService.isConnected) {
        _scheduleSync();
      }

      notifyListeners();

      return queueId;
    } catch (e) {
      if (kDebugMode) {
        Logger.error('Error adding to queue', 'offline', e);
      }
      rethrow;
    }
  }

  /// Get sync statistics
  Future<Map<String, dynamic>> getSyncStats() async {
    try {
      final dbStats = await _databaseHelper.getDatabaseStats();
      final connectivityInfo = await _connectivityService.getConnectivityInfo();

      return {
        'database': dbStats,
        'connectivity': connectivityInfo,
        'isSyncing': _isSyncing,
        'syncErrors': _syncErrors,
        'isInitialized': _isInitialized,
      };
    } catch (e) {
      if (kDebugMode) {
        Logger.error('Error getting sync stats', 'offline', e);
      }
      rethrow;
    }
  }

  /// Force sync operation
  Future<void> forceSync() async {
    if (!_connectivityService.isConnected) {
      throw Exception('Cannot sync: no internet connection');
    }

    await _performSync();
  }

  /// Clear sync errors
  void clearSyncErrors() {
    _syncErrors.clear();
    notifyListeners();
  }

  /// Get pending sync count
  Future<int> getPendingSyncCount() async {
    try {
      final queueItems = await _databaseHelper.getOfflineQueue();
      return queueItems.length;
    } catch (e) {
      if (kDebugMode) {
        Logger.error('Error getting pending sync count', 'offline', e);
      }
      return 0;
    }
  }

  /// Check if entity needs sync
  Future<bool> needsSync(String entityType, String entityId) async {
    try {
      final syncStatus =
          await _databaseHelper.getSyncStatus(entityType, entityId);
      return syncStatus != null &&
          syncStatus['sync_status'] != SyncStatus.synced.name;
    } catch (e) {
      if (kDebugMode) {
        Logger.error('Error checking sync status', 'offline', e);
      }
      return false;
    }
  }

  /// Wait for sync to complete
  Future<void> waitForSync(
      {Duration timeout = const Duration(seconds: 60)}) async {
    if (!_isSyncing) return;

    final completer = Completer<void>();
    Timer? timeoutTimer;

    // Set timeout
    timeoutTimer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.completeError(TimeoutException('Sync timeout', timeout));
      }
    });

    // Listen for sync completion
    void listener() {
      if (!_isSyncing && !completer.isCompleted) {
        timeoutTimer?.cancel();
        completer.complete();
      }
    }

    addListener(listener);

    try {
      await completer.future;
    } finally {
      removeListener(listener);
      timeoutTimer.cancel();
    }
  }

  /// Dispose resources
  @override
  void dispose() {
    _syncTimer?.cancel();
    _connectivityService.removeListener(_onConnectivityChanged);
    super.dispose();
  }

  /// Reset service (useful for testing)
  Future<void> reset() async {
    _syncTimer?.cancel();
    _connectivityService.removeListener(_onConnectivityChanged);

    _isInitialized = false;
    _isSyncing = false;
    _syncErrors.clear();

    notifyListeners();
  }

  /// Fetch products from API and cache them locally (for offline listing)
  Future<void> fetchAndCacheProducts(
      {void Function(double progress)? onProgress}) async {
    try {
      final response = await ApiClient.get('/api/v1/products');
      if (response.statusCode == 200 && response.data != null) {
        final productResponse =
            ProductListResponseModel.fromJson(response.data);
        final products = productResponse.products;
        int total = products.length;
        int current = 0;
        for (final product in products) {
          await _databaseHelper.insertOrUpdateProduct(product.toMap());
          current++;
          if (onProgress != null && total > 0) {
            onProgress(current / total);
          }
        }
      } else {
        throw Exception('Failed to fetch products from API');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      rethrow;
    }
  }

  /// Sync product cache: clear and refresh all products from server
  Future<void> syncProductCache(
      {void Function(double progress)? onProgress}) async {
    try {
      // Optionally clear local cache before syncing
      await _databaseHelper.clearTable('products');
      await fetchAndCacheProducts(onProgress: onProgress);
    } catch (e, s) {
      ApiClient.logError(e, s);
      rethrow;
    }
  }

  /// Fetch sales from API and cache them locally (for offline support)
  Future<void> fetchAndCacheSales(
      {void Function(double progress)? onProgress}) async {
    try {
      final response = await ApiClient.get('/api/v1/sales');
      if (response.statusCode == 200 && response.data != null) {
        final sales = response.data['sales'] as List<dynamic>;
        int total = sales.length;
        int current = 0;
        for (final sale in sales) {
          // Insert sale and its items
          final saleMap = Map<String, dynamic>.from(sale);
          final items = (saleMap['items'] as List<dynamic>? ?? [])
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
          await _databaseHelper.insertOrUpdateSale(saleMap, items);
          current++;
          if (onProgress != null && total > 0) {
            onProgress(current / total);
          }
        }
      } else {
        throw Exception('Failed to fetch sales from API');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      rethrow;
    }
  }

  /// Sync sales cache: clear and refresh all sales from server
  Future<void> syncSalesCache(
      {void Function(double progress)? onProgress}) async {
    try {
      await _databaseHelper.clearTable('sales');
      await _databaseHelper.clearTable('sale_items');
      await fetchAndCacheSales(onProgress: onProgress);
    } catch (e, s) {
      ApiClient.logError(e, s);
      rethrow;
    }
  }

  /// Push local (offline) sales to the server
  Future<void> pushLocalSalesToServer() async {
    try {
      final unsyncedSales = await _databaseHelper.getAllSales(needsSync: true);
      for (final sale in unsyncedSales) {
        final saleId = sale['id'];
        final saleItems = await _databaseHelper.getSaleItems(saleId);
        final salePayload = {
          ...sale,
          'items': saleItems,
        };
        // TODO: Replace with actual API endpoint and payload structure
        final response = await ApiClient.post('/api/v1/sales', salePayload);
        if (response.statusCode == 200) {
          await _databaseHelper.updateSaleSyncStatus(saleId, false);
          // Optionally update inventory or handle reconciliation here
        } else {
          throw Exception('Failed to sync sale $saleId');
        }
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      rethrow;
    }
  }

  // MARK: - Expense Sync Methods

  /// Fetch and cache expenses from API
  Future<void> fetchAndCacheExpenses({
    Function(double)? onProgress,
    DateTimeRange? dateRange,
    String? category,
  }) async {
    // Check if expense offline features are enabled
    if (!OfflineFeatureHelper.shouldUseOffline('expenses')) {
      throw Exception('Offline expense features are disabled');
    }

    try {
      onProgress?.call(0.1);

      Map<String, dynamic>? query = {};
      if (dateRange != null) {
        query = {
          'start_date': dateRange.start.toIso8601String(),
          'end_date': dateRange.end.toIso8601String(),
        };
      }
      if (category != null) {
        query = {...query, 'category': category};
      }

      final response = await ApiClient.get('/api/v1/expenses', query: query);
      onProgress?.call(0.5);

      if (response.statusCode == 200) {
        final data = response.data['expenses'] as List;

        for (int i = 0; i < data.length; i++) {
          final expenseData = data[i];
          await _databaseHelper.insertOrUpdateExpense(expenseData);

          // Update progress
          onProgress?.call(0.5 + (0.4 * (i + 1) / data.length));
        }

        if (kDebugMode) {
          Logger.info('Cached ${data.length} expenses locally', 'offline');
        }
      }

      onProgress?.call(1.0);
    } catch (e, s) {
      ApiClient.logError(e, s);
      rethrow;
    }
  }

  /// Sync expenses cache (clear and refresh all expenses)
  Future<void> syncExpensesCache({Function(double)? onProgress}) async {
    // Check if expense offline features are enabled
    if (!OfflineFeatureHelper.shouldUseOffline('expenses')) {
      throw Exception('Offline expense features are disabled');
    }

    try {
      onProgress?.call(0.1);

      // Clear existing cache
      final db = await _databaseHelper.database;
      await db.delete('expenses', where: 'needs_sync = 0');

      onProgress?.call(0.3);

      // Fetch fresh data from server
      await fetchAndCacheExpenses(onProgress: (progress) {
        onProgress?.call(0.3 + (0.7 * progress));
      });
    } catch (e, s) {
      ApiClient.logError(e, s);
      rethrow;
    }
  }

  /// Push local expenses to server
  Future<void> pushLocalExpensesToServer({Function(double)? onProgress}) async {
    // Check if expense offline features are enabled
    if (!OfflineFeatureHelper.shouldUseOffline('expenses')) {
      throw Exception('Offline expense features are disabled');
    }

    try {
      final unsyncedExpenses = await _databaseHelper.getExpensesNeedingSync();

      if (unsyncedExpenses.isEmpty) {
        onProgress?.call(1.0);
        return;
      }

      for (int i = 0; i < unsyncedExpenses.length; i++) {
        final expense = unsyncedExpenses[i];
        final localId = expense['local_id'];

        try {
          // Mark as syncing
          await _databaseHelper.updateExpenseSyncStatus(
            localId,
            'syncing',
          );

          // Post to server
          final response = await ApiClient.post('/api/v1/expenses', expense);

          if (response.statusCode == 200 || response.statusCode == 201) {
            // Update with server ID and mark as synced
            final serverExpenseId = response.data['id'];
            await _databaseHelper.updateExpenseSyncStatus(
              localId,
              'synced',
              needsSync: false,
              lastSyncedAt: DateTime.now().toIso8601String(),
              serverId: serverExpenseId,
            );
          } else {
            throw Exception('Failed to sync expense $localId');
          }

          // Update progress
          onProgress?.call((i + 1) / unsyncedExpenses.length);
        } catch (e) {
          // Mark as error and increment retry count
          final currentRetryCount = expense['retry_count'] ?? 0;
          await _databaseHelper.updateExpenseSyncStatus(
            localId,
            'error',
            retryCount: currentRetryCount + 1,
          );
          rethrow;
        }
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      rethrow;
    }
  }
}
