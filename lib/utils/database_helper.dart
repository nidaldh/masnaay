import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Database helper class for managing local SQLite database
/// Handles offline data storage, sync status tracking, and queue management
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  /// Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database
  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'mahaly_offline.db');

    return await openDatabase(
      path,
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: _onOpen,
    );
  }

  /// Create database tables
  Future<void> _onCreate(Database db, int version) async {
    try {
      // Products table for offline product data
      await db.execute('''
        CREATE TABLE IF NOT EXISTS products (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          product_id TEXT UNIQUE NOT NULL,
          name TEXT NOT NULL,
          quantity REAL NOT NULL,
          sale_price REAL NOT NULL,
          cost_price REAL,
          reservation_price REAL,
          is_countable INTEGER NOT NULL,
          attributes TEXT,
          barcodes TEXT,
          is_cached INTEGER NOT NULL,
          last_synced_at TEXT,
          sync_status TEXT NOT NULL DEFAULT 'synced',
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      // Sync status table for tracking entity sync states
      await db.execute('''
        CREATE TABLE IF NOT EXISTS sync_status (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          entity_type TEXT NOT NULL,
          entity_id TEXT NOT NULL,
          sync_status TEXT NOT NULL,
          last_sync_at TEXT,
          error_message TEXT,
          retry_count INTEGER DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          UNIQUE(entity_type, entity_id)
        )
      ''');

      // Offline queue table for operations to sync when online
      await db.execute('''
        CREATE TABLE IF NOT EXISTS offline_queue (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          operation_type TEXT NOT NULL,
          entity_type TEXT NOT NULL,
          entity_data TEXT NOT NULL,
          priority INTEGER DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          retry_count INTEGER DEFAULT 0,
          error_message TEXT
        )
      ''');

      // Sales table for offline sales data
      await db.execute('''
        CREATE TABLE IF NOT EXISTS sales (
          id TEXT PRIMARY KEY,
          customer_id TEXT,
          total_amount REAL NOT NULL,
          discount_amount REAL DEFAULT 0,
          tax_amount REAL DEFAULT 0,
          payment_method TEXT,
          status TEXT DEFAULT 'completed',
          offline_id TEXT UNIQUE,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          needs_sync INTEGER DEFAULT 0,
          is_deleted INTEGER DEFAULT 0,
          created_by TEXT,
          updated_by TEXT
        )
      ''');

      // Sale items table for offline sale items
      await db.execute('''
        CREATE TABLE IF NOT EXISTS sale_items (
          id TEXT PRIMARY KEY,
          sale_id TEXT NOT NULL,
          product_id TEXT NOT NULL,
          quantity INTEGER NOT NULL,
          unit_price REAL NOT NULL,
          total_price REAL NOT NULL,
          offline_id TEXT UNIQUE,
          needs_sync INTEGER DEFAULT 0,
          created_by TEXT,
          updated_by TEXT,
          FOREIGN KEY (sale_id) REFERENCES sales (id)
        )
      ''');

      // Create indexes for better performance
      await db.execute(
          'CREATE INDEX idx_products_product_id ON products(product_id)');
      await db.execute(
          'CREATE INDEX idx_products_sync_status ON products(sync_status)');
      await db.execute(
          'CREATE INDEX idx_sync_status_entity ON sync_status(entity_type, entity_id)');
      await db.execute(
          'CREATE INDEX idx_sync_status_status ON sync_status(sync_status)');
      await db.execute(
          'CREATE INDEX idx_offline_queue_priority ON offline_queue(priority)');
      await db.execute(
          'CREATE INDEX idx_offline_queue_created_at ON offline_queue(created_at)');
      await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_sales_needs_sync ON sales(needs_sync)');
      await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_sale_items_sale_id ON sale_items(sale_id)');

      if (kDebugMode) {
        print('Database tables created successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error creating database tables: $e');
      }
      rethrow;
    }
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (kDebugMode) {
      print('Upgrading database from version $oldVersion to $newVersion');
    }
    if (oldVersion < 2) {
      await db.execute(
          "ALTER TABLE products ADD COLUMN sync_status TEXT NOT NULL DEFAULT 'synced'");
      await db.execute(
          'CREATE INDEX idx_products_sync_status ON products(sync_status)');
    }
    if (oldVersion < 3) {
      await db.execute(
          "ALTER TABLE products ADD COLUMN created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP");
      await db.execute(
          "ALTER TABLE products ADD COLUMN updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP");
    }
    if (oldVersion < 4) {
      // Add contacts table for offline contact management
      await db.execute('''
        CREATE TABLE IF NOT EXISTS contacts (
          id TEXT PRIMARY KEY,
          local_id TEXT UNIQUE,
          name TEXT NOT NULL,
          phone TEXT,
          type TEXT NOT NULL,
          city_name TEXT,
          city_id TEXT,
          address TEXT,
          balance REAL DEFAULT 0,
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          last_synced_at TEXT,
          needs_sync INTEGER DEFAULT 1,
          is_offline_only INTEGER DEFAULT 0,
          sync_status TEXT NOT NULL DEFAULT 'pending'
        )
      ''');

      // Create performance indexes for contacts
      await db.execute('CREATE INDEX idx_contacts_name ON contacts(name)');
      await db.execute('CREATE INDEX idx_contacts_phone ON contacts(phone)');
      await db.execute('CREATE INDEX idx_contacts_type ON contacts(type)');
      await db.execute(
          'CREATE INDEX idx_contacts_needs_sync ON contacts(needs_sync)');
      await db.execute(
          'CREATE INDEX idx_contacts_search ON contacts(name, phone, type)');
      await db.execute(
          'CREATE INDEX idx_contacts_type_name ON contacts(type, name)');
    }
    if (oldVersion < 5) {
      // Add expenses table for offline expense management
      await db.execute('''
        CREATE TABLE IF NOT EXISTS expenses (
          id INTEGER PRIMARY KEY,
          local_id TEXT UNIQUE,
          name TEXT NOT NULL,
          category TEXT NOT NULL,
          date TEXT NOT NULL,
          total REAL NOT NULL,
          paid_amount REAL NOT NULL DEFAULT 0,
          unpaid_amount REAL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          last_synced_at TEXT,
          needs_sync INTEGER DEFAULT 1,
          is_offline_only INTEGER DEFAULT 0,
          sync_status TEXT NOT NULL DEFAULT 'pending',
          retry_count INTEGER DEFAULT 0,
          payments_count INTEGER DEFAULT 0
        )
      ''');

      // Create performance indexes for expenses
      await db.execute('CREATE INDEX idx_expenses_name ON expenses(name)');
      await db
          .execute('CREATE INDEX idx_expenses_category ON expenses(category)');
      await db.execute('CREATE INDEX idx_expenses_date ON expenses(date)');
      await db.execute(
          'CREATE INDEX idx_expenses_needs_sync ON expenses(needs_sync)');
      await db.execute(
          'CREATE INDEX idx_expenses_sync_status ON expenses(sync_status)');
      await db.execute(
          'CREATE INDEX idx_expenses_search ON expenses(name, category, date)');
    }
  }

  /// Handle database open
  Future<void> _onOpen(Database db) async {
    if (kDebugMode) {
      print('Database opened successfully');
    }

    // Ensure contacts table has all required columns (for existing databases)
    await _ensureContactsTableColumns(db);
  }

  /// Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  // MARK: - Product Operations

  /// Insert or update product
  Future<int> insertOrUpdateProduct(Map<String, dynamic> product) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    product['updated_at'] = now;
    if (!product.containsKey('created_at')) {
      product['created_at'] = now;
    }

    try {
      return await db.insert(
        'products',
        product,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error inserting/updating product: $e');
      }
      rethrow;
    }
  }

  /// Get product by ID
  Future<Map<String, dynamic>?> getProduct(String productId) async {
    final db = await database;

    try {
      final List<Map<String, dynamic>> results = await db.query(
        'products',
        where: 'product_id = ?',
        whereArgs: [productId],
        limit: 1,
      );

      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting product: $e');
      }
      rethrow;
    }
  }

  /// Get all products
  Future<List<Map<String, dynamic>>> getAllProducts() async {
    final db = await database;

    try {
      return await db.query(
        'products',
        orderBy: 'name ASC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting all products: $e');
      }
      rethrow;
    }
  }

  /// Get products by sync status
  Future<List<Map<String, dynamic>>> getProductsBySyncStatus(
      String syncStatus) async {
    final db = await database;

    try {
      return await db.query(
        'products',
        where: 'sync_status = ?',
        whereArgs: [syncStatus],
        orderBy: 'updated_at DESC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting products by sync status: $e');
      }
      rethrow;
    }
  }

  /// Update product sync status
  Future<int> updateProductSyncStatus(String productId, String syncStatus,
      {String? errorMessage}) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    try {
      return await db.update(
        'products',
        {
          'sync_status': syncStatus,
          'last_sync_at': now,
          'updated_at': now,
        },
        where: 'product_id = ?',
        whereArgs: [productId],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error updating product sync status: $e');
      }
      rethrow;
    }
  }

  /// Delete product
  Future<int> deleteProduct(String productId) async {
    final db = await database;

    try {
      return await db.delete(
        'products',
        where: 'product_id = ?',
        whereArgs: [productId],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting product: $e');
      }
      rethrow;
    }
  }

  // MARK: - Sync Status Operations

  /// Update sync status for an entity
  Future<int> updateSyncStatus(
      String entityType, String entityId, String syncStatus,
      {String? errorMessage}) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    try {
      return await db.insert(
        'sync_status',
        {
          'entity_type': entityType,
          'entity_id': entityId,
          'sync_status': syncStatus,
          'last_sync_at': now,
          'error_message': errorMessage,
          'created_at': now,
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error updating sync status: $e');
      }
      rethrow;
    }
  }

  /// Get sync status for an entity
  Future<Map<String, dynamic>?> getSyncStatus(
      String entityType, String entityId) async {
    final db = await database;

    try {
      final List<Map<String, dynamic>> results = await db.query(
        'sync_status',
        where: 'entity_type = ? AND entity_id = ?',
        whereArgs: [entityType, entityId],
        limit: 1,
      );

      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting sync status: $e');
      }
      rethrow;
    }
  }

  /// Get entities by sync status
  Future<List<Map<String, dynamic>>> getEntitiesBySyncStatus(
      String entityType, String syncStatus) async {
    final db = await database;

    try {
      return await db.query(
        'sync_status',
        where: 'entity_type = ? AND sync_status = ?',
        whereArgs: [entityType, syncStatus],
        orderBy: 'updated_at ASC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting entities by sync status: $e');
      }
      rethrow;
    }
  }

  // MARK: - Offline Queue Operations

  /// Add operation to offline queue
  Future<int> addToOfflineQueue(
      String operationType, String entityType, Map<String, dynamic> entityData,
      {int priority = 0}) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    try {
      return await db.insert(
        'offline_queue',
        {
          'operation_type': operationType,
          'entity_type': entityType,
          'entity_data': jsonEncode(entityData), // Store as JSON
          'priority': priority,
          'created_at': now,
          'updated_at': now,
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error adding to offline queue: $e');
      }
      rethrow;
    }
  }

  /// Get offline queue items
  Future<List<Map<String, dynamic>>> getOfflineQueue({int? limit}) async {
    final db = await database;

    try {
      return await db.query(
        'offline_queue',
        orderBy: 'priority DESC, created_at ASC',
        limit: limit,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting offline queue: $e');
      }
      rethrow;
    }
  }

  /// Remove item from offline queue
  Future<int> removeFromOfflineQueue(int queueId) async {
    final db = await database;

    try {
      return await db.delete(
        'offline_queue',
        where: 'id = ?',
        whereArgs: [queueId],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error removing from offline queue: $e');
      }
      rethrow;
    }
  }

  /// Update queue item retry count
  Future<int> updateQueueRetryCount(int queueId, int retryCount,
      {String? errorMessage}) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    try {
      return await db.update(
        'offline_queue',
        {
          'retry_count': retryCount,
          'error_message': errorMessage,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: [queueId],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error updating queue retry count: $e');
      }
      rethrow;
    }
  }

  // MARK: - Sales Operations

  /// Insert or update sale (with transaction)
  Future<void> insertOrUpdateSale(
      Map<String, dynamic> sale, List<Map<String, dynamic>> saleItems) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().toIso8601String();
    sale['updated_at'] = now;
    if (!sale.containsKey('created_at')) {
      sale['created_at'] = now;
    }
    batch.insert('sales', sale, conflictAlgorithm: ConflictAlgorithm.replace);
    // Remove old sale items for this sale
    batch.delete('sale_items', where: 'sale_id = ?', whereArgs: [sale['id']]);
    // Insert new sale items
    for (final item in saleItems) {
      batch.insert('sale_items', item,
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    try {
      await batch.commit(noResult: true);
    } catch (e) {
      if (kDebugMode) {
        print('Error inserting/updating sale: $e');
      }
      rethrow;
    }
  }

  /// Get sale by ID (with items)
  Future<Map<String, dynamic>?> getSale(String saleId) async {
    final db = await database;
    try {
      final sales = await db.query('sales',
          where: 'id = ?', whereArgs: [saleId], limit: 1);
      if (sales.isEmpty) return null;
      final saleItems = await db
          .query('sale_items', where: 'sale_id = ?', whereArgs: [saleId]);
      return {
        ...sales.first,
        'items': saleItems,
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error getting sale: $e');
      }
      rethrow;
    }
  }

  /// Get all sales (optionally by sync status)
  Future<List<Map<String, dynamic>>> getAllSales({bool? needsSync}) async {
    final db = await database;
    try {
      final where = needsSync != null ? 'needs_sync = ?' : null;
      final whereArgs = needsSync != null ? [needsSync ? 1 : 0] : null;
      return await db.query('sales',
          where: where, whereArgs: whereArgs, orderBy: 'created_at DESC');
    } catch (e) {
      if (kDebugMode) {
        print('Error getting all sales: $e');
      }
      rethrow;
    }
  }

  /// Get sale items for a sale
  Future<List<Map<String, dynamic>>> getSaleItems(String saleId) async {
    final db = await database;
    try {
      return await db
          .query('sale_items', where: 'sale_id = ?', whereArgs: [saleId]);
    } catch (e) {
      if (kDebugMode) {
        print('Error getting sale items: $e');
      }
      rethrow;
    }
  }

  /// Update sale sync status
  Future<int> updateSaleSyncStatus(String saleId, bool needsSync) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    try {
      return await db.update(
        'sales',
        {'needs_sync': needsSync ? 1 : 0, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [saleId],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error updating sale sync status: $e');
      }
      rethrow;
    }
  }

  /// Delete sale (soft delete)
  Future<int> softDeleteSale(String saleId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    try {
      return await db.update(
        'sales',
        {'is_deleted': 1, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [saleId],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error soft deleting sale: $e');
      }
      rethrow;
    }
  }

  // MARK: - Contact Operations (Following Product Pattern)

  /// Insert or update contact
  Future<int> insertOrUpdateContact(Map<String, dynamic> contact) async {
    final db = await database;
    try {
      // Add timestamp fields
      contact['updated_at'] = DateTime.now().toIso8601String();
      if (contact['created_at'] == null) {
        contact['created_at'] = DateTime.now().toIso8601String();
      }

      // Generate local_id if not present and no server id
      if (contact['id'] == null && contact['local_id'] == null) {
        contact['local_id'] = 'local_${DateTime.now().millisecondsSinceEpoch}';
      }

      return await db.insert(
        'contacts',
        contact,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error inserting/updating contact: $e');
      }
      rethrow;
    }
  }

  /// Get all contacts
  Future<List<Map<String, dynamic>>> getAllContacts() async {
    final db = await database;
    try {
      return await db.query('contacts', orderBy: 'name ASC');
    } catch (e) {
      if (kDebugMode) {
        print('Error getting contacts: $e');
      }
      return [];
    }
  }

  /// Get contact by ID
  Future<Map<String, dynamic>?> getContact(dynamic id) async {
    final db = await database;
    try {
      final results = await db.query(
        'contacts',
        where: 'id = ? OR local_id = ?',
        whereArgs: [id.toString(), id.toString()],
        limit: 1,
      );

      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting contact: $e');
      }
      return null;
    }
  }

  /// Get contacts by type
  Future<List<Map<String, dynamic>>> getContactsByType(String type) async {
    final db = await database;
    try {
      return await db.query(
        'contacts',
        where: 'type = ?',
        whereArgs: [type],
        orderBy: 'name ASC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting contacts by type: $e');
      }
      return [];
    }
  }

  /// Search contacts offline
  Future<List<Map<String, dynamic>>> searchContactsOffline({
    String? query,
    String? type,
  }) async {
    final db = await database;
    try {
      if (query == null || query.trim().isEmpty) {
        // Return all contacts of specified type or all contacts
        if (type != null) {
          return await getContactsByType(type);
        } else {
          return await getAllContacts();
        }
      }

      // Search in name and phone fields
      final searchQuery = '%${query.trim().toLowerCase()}%';
      String whereClause = '(LOWER(name) LIKE ? OR LOWER(phone) LIKE ?)';
      List<dynamic> whereArgs = [searchQuery, searchQuery];

      // Add type filter if specified
      if (type != null) {
        whereClause += ' AND type = ?';
        whereArgs.add(type);
      }

      return await db.query(
        'contacts',
        where: whereClause,
        whereArgs: whereArgs,
        orderBy: 'name ASC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error searching contacts: $e');
      }
      return [];
    }
  }

  /// Get contacts needing sync
  Future<List<Map<String, dynamic>>> getContactsNeedingSync() async {
    final db = await database;
    try {
      return await db.query(
        'contacts',
        where: 'needs_sync = ?',
        whereArgs: [1],
        orderBy: 'updated_at ASC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting contacts needing sync: $e');
      }
      return [];
    }
  }

  /// Mark contact as synced
  Future<void> markContactAsSynced(dynamic id, DateTime syncTime) async {
    final db = await database;
    try {
      await db.update(
        'contacts',
        {
          'needs_sync': 0,
          'last_synced_at': syncTime.toIso8601String(),
          'sync_status': 'synced',
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ? OR local_id = ?',
        whereArgs: [id.toString(), id.toString()],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error marking contact as synced: $e');
      }
      rethrow;
    }
  }

  /// Mark contact for sync
  Future<void> markContactForSync(dynamic id) async {
    final db = await database;
    try {
      await db.update(
        'contacts',
        {
          'needs_sync': 1,
          'sync_status': 'pending',
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ? OR local_id = ?',
        whereArgs: [id.toString(), id.toString()],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error marking contact for sync: $e');
      }
      rethrow;
    }
  }

  /// Delete contact (soft delete)
  Future<int> deleteContact(dynamic id) async {
    final db = await database;
    try {
      return await db.delete(
        'contacts',
        where: 'id = ? OR local_id = ?',
        whereArgs: [id.toString(), id.toString()],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting contact: $e');
      }
      rethrow;
    }
  }

  /// Get contact statistics
  Future<Map<String, int>> getContactStats() async {
    final db = await database;
    try {
      final totalResult =
          await db.rawQuery('SELECT COUNT(*) as count FROM contacts');
      final customersResult = await db.rawQuery(
          'SELECT COUNT(*) as count FROM contacts WHERE type = ?',
          ['customer']);
      final vendorsResult = await db.rawQuery(
          'SELECT COUNT(*) as count FROM contacts WHERE type = ?', ['vendor']);
      final needsSyncResult = await db.rawQuery(
          'SELECT COUNT(*) as count FROM contacts WHERE needs_sync = 1');

      return {
        'total': totalResult.first['count'] as int,
        'customers': customersResult.first['count'] as int,
        'vendors': vendorsResult.first['count'] as int,
        'needsSync': needsSyncResult.first['count'] as int,
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error getting contact stats: $e');
      }
      return {
        'total': 0,
        'customers': 0,
        'vendors': 0,
        'needsSync': 0,
      };
    }
  }

  // MARK: - Utility Methods

  /// Get database statistics
  Future<Map<String, int>> getDatabaseStats() async {
    final db = await database;

    try {
      final productCount = Sqflite.firstIntValue(
              await db.rawQuery('SELECT COUNT(*) FROM products')) ??
          0;

      final syncStatusCount = Sqflite.firstIntValue(
              await db.rawQuery('SELECT COUNT(*) FROM sync_status')) ??
          0;

      final queueCount = Sqflite.firstIntValue(
              await db.rawQuery('SELECT COUNT(*) FROM offline_queue')) ??
          0;

      return {
        'products': productCount,
        'sync_status': syncStatusCount,
        'offline_queue': queueCount,
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error getting database stats: $e');
      }
      rethrow;
    }
  }

  /// Clear all data (for testing/reset purposes)
  Future<void> clearAllData() async {
    final db = await database;

    try {
      await db.delete('products');
      await db.delete('sync_status');
      await db.delete('offline_queue');
      await db.delete('sales');
      await db.delete('sale_items');
      await db.delete('contacts');

      if (kDebugMode) {
        print('All data cleared from database');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing database: $e');
      }
      rethrow;
    }
  }

  /// Search products offline by name or barcode (case-insensitive)
  Future<List<Map<String, dynamic>>> searchProductsOffline(
      {String? query}) async {
    final db = await database;
    try {
      if (query == null || query.trim().isEmpty) {
        // Return all products if no query
        return await db.query('products', orderBy: 'name ASC');
      }
      final likeQuery = '%${query.trim().toLowerCase()}%';
      return await db.query(
        'products',
        where: 'LOWER(name) LIKE ? OR LOWER(barcodes) LIKE ?',
        whereArgs: [likeQuery, likeQuery],
        orderBy: 'name ASC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error searching products offline: $e');
      }
      rethrow;
    }
  }

  /// Clear all rows from a table
  Future<void> clearTable(String tableName) async {
    final db = await database;
    try {
      await db.delete(tableName);
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing table: $e');
      }
      rethrow;
    }
  }

  /// Check if a column exists in a table
  Future<bool> _columnExists(
      Database db, String tableName, String columnName) async {
    try {
      final result = await db.rawQuery("PRAGMA table_info($tableName)");
      return result.any((column) => column['name'] == columnName);
    } catch (e) {
      return false;
    }
  }

  /// Ensure contacts table has all required columns (for existing databases)
  Future<void> _ensureContactsTableColumns(Database db) async {
    try {
      // Check if contacts table exists
      final tableExists = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='contacts'");

      if (tableExists.isEmpty) {
        // Table doesn't exist, create it
        await db.execute('''
          CREATE TABLE contacts (
            id TEXT PRIMARY KEY,
            local_id TEXT UNIQUE,
            name TEXT NOT NULL,
            phone TEXT,
            type TEXT NOT NULL,
            city_name TEXT,
            city_id TEXT,
            address TEXT,
            balance REAL DEFAULT 0,
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            last_synced_at TEXT,
            needs_sync INTEGER DEFAULT 1,
            is_offline_only INTEGER DEFAULT 0,
            sync_status TEXT NOT NULL DEFAULT 'pending'
          )
        ''');

        // Create indexes
        await db.execute('CREATE INDEX idx_contacts_name ON contacts(name)');
        await db.execute('CREATE INDEX idx_contacts_phone ON contacts(phone)');
        await db.execute('CREATE INDEX idx_contacts_type ON contacts(type)');
        await db.execute(
            'CREATE INDEX idx_contacts_needs_sync ON contacts(needs_sync)');
        await db.execute(
            'CREATE INDEX idx_contacts_search ON contacts(name, phone, type)');
        await db.execute(
            'CREATE INDEX idx_contacts_type_name ON contacts(type, name)');

        if (kDebugMode) {
          print('Created contacts table with all columns');
        }
        return;
      }

      // Table exists, check for missing columns and add them
      final columnsToAdd = {
        'last_synced_at': 'TEXT',
        'needs_sync': 'INTEGER DEFAULT 1',
        'is_offline_only': 'INTEGER DEFAULT 0',
        'sync_status': 'TEXT NOT NULL DEFAULT \'pending\'',
        'created_at': 'TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP',
        'updated_at': 'TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP',
        'local_id': 'TEXT UNIQUE',
      };

      for (final entry in columnsToAdd.entries) {
        final columnName = entry.key;
        final columnDef = entry.value;

        if (!await _columnExists(db, 'contacts', columnName)) {
          await db.execute(
              'ALTER TABLE contacts ADD COLUMN $columnName $columnDef');
          if (kDebugMode) {
            print('Added missing column $columnName to contacts table');
          }
        }
      }

      // Ensure indexes exist (they'll be ignored if they already exist)
      try {
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_contacts_name ON contacts(name)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_contacts_phone ON contacts(phone)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_contacts_type ON contacts(type)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_contacts_needs_sync ON contacts(needs_sync)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_contacts_search ON contacts(name, phone, type)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_contacts_type_name ON contacts(type, name)');
      } catch (e) {
        // Ignore index creation errors - they might already exist
        if (kDebugMode) {
          print('Index creation warning (likely already exist): $e');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error ensuring contacts table columns: $e');
      }
      rethrow;
    }
  }

  // MARK: - Expense Operations (Following Contact Pattern)

  /// Insert or update expense
  Future<int> insertOrUpdateExpense(Map<String, dynamic> expense) async {
    try {
      final db = await database;

      // Check if expense exists by local_id or id
      final existingExpense = await db.query(
        'expenses',
        where: 'local_id = ? OR id = ?',
        whereArgs: [expense['local_id'], expense['id']],
        limit: 1,
      );

      if (existingExpense.isNotEmpty) {
        // Update existing expense
        return await db.update(
          'expenses',
          expense,
          where: 'local_id = ? OR id = ?',
          whereArgs: [expense['local_id'], expense['id']],
        );
      } else {
        // Insert new expense
        return await db.insert('expenses', expense);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error inserting/updating expense: $e');
      }
      rethrow;
    }
  }

  /// Get all expenses
  Future<List<Map<String, dynamic>>> getAllExpenses() async {
    try {
      final db = await database;
      return await db.query('expenses', orderBy: 'date DESC, created_at DESC');
    } catch (e) {
      if (kDebugMode) {
        print('Error getting all expenses: $e');
      }
      return [];
    }
  }

  /// Get expense by ID
  Future<Map<String, dynamic>?> getExpenseById(int id) async {
    try {
      final db = await database;
      final result = await db.query(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting expense by ID: $e');
      }
      return null;
    }
  }

  /// Get expense by local ID
  Future<Map<String, dynamic>?> getExpenseByLocalId(String localId) async {
    try {
      final db = await database;
      final result = await db.query(
        'expenses',
        where: 'local_id = ?',
        whereArgs: [localId],
        limit: 1,
      );
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting expense by local ID: $e');
      }
      return null;
    }
  }

  /// Get expenses that need sync
  Future<List<Map<String, dynamic>>> getExpensesNeedingSync() async {
    try {
      final db = await database;
      return await db.query(
        'expenses',
        where: 'needs_sync = ?',
        whereArgs: [1],
        orderBy: 'created_at ASC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting expenses needing sync: $e');
      }
      return [];
    }
  }

  /// Update expense sync status
  Future<int> updateExpenseSyncStatus(
    String localId,
    String syncStatus, {
    bool? needsSync,
    String? lastSyncedAt,
    int? serverId,
    int? retryCount,
  }) async {
    try {
      final db = await database;
      final updateData = <String, dynamic>{
        'sync_status': syncStatus,
      };

      if (needsSync != null) {
        updateData['needs_sync'] = needsSync ? 1 : 0;
      }
      if (lastSyncedAt != null) {
        updateData['last_synced_at'] = lastSyncedAt;
      }
      if (serverId != null) {
        updateData['id'] = serverId;
      }
      if (retryCount != null) {
        updateData['retry_count'] = retryCount;
      }

      return await db.update(
        'expenses',
        updateData,
        where: 'local_id = ?',
        whereArgs: [localId],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error updating expense sync status: $e');
      }
      return 0;
    }
  }

  /// Delete expense
  Future<int> deleteExpense(int id) async {
    try {
      final db = await database;
      return await db.delete(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting expense: $e');
      }
      return 0;
    }
  }

  /// Search expenses
  Future<List<Map<String, dynamic>>> searchExpenses(String query) async {
    try {
      final db = await database;
      return await db.query(
        'expenses',
        where: 'name LIKE ? OR category LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'date DESC, created_at DESC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error searching expenses: $e');
      }
      return [];
    }
  }

  /// Get expenses by category
  Future<List<Map<String, dynamic>>> getExpensesByCategory(
      String category) async {
    try {
      final db = await database;
      return await db.query(
        'expenses',
        where: 'category = ?',
        whereArgs: [category],
        orderBy: 'date DESC, created_at DESC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting expenses by category: $e');
      }
      return [];
    }
  }

  /// Get expenses by date range
  Future<List<Map<String, dynamic>>> getExpensesByDateRange(
    String startDate,
    String endDate,
  ) async {
    try {
      final db = await database;
      return await db.query(
        'expenses',
        where: 'date >= ? AND date <= ?',
        whereArgs: [startDate, endDate],
        orderBy: 'date DESC, created_at DESC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting expenses by date range: $e');
      }
      return [];
    }
  }
}
