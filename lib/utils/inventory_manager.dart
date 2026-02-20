import 'dart:async';
import 'package:flutter/foundation.dart';
import 'database_helper.dart';

/// InventoryManager handles real-time stock tracking and updates for offline sales
class InventoryManager {
  static final InventoryManager _instance = InventoryManager._internal();
  final _lock = Object();

  factory InventoryManager() => _instance;
  InventoryManager._internal();

  /// Get current stock for a product
  Future<num> getStock(String productId) async {
    final db = DatabaseHelper();
    final product = await db.getProduct(productId);
    if (product == null) return 0;
    return product['quantity'] ?? 0;
  }

  /// Validate if enough stock is available for a sale
  Future<bool> validateStock(String productId, int requestedQty) async {
    final currentStock = await getStock(productId);
    return currentStock >= requestedQty;
  }

  /// Batch update inventory for a list of sale items (atomic)
  Future<void> updateInventoryBatch(
      List<Map<String, dynamic>> saleItems) async {
    final db = await DatabaseHelper().database;
    // Use a transaction for atomicity
    await db.transaction((txn) async {
      for (final item in saleItems) {
        final productId = item['product_id'];
        final qty = item['quantity'] as int;
        // Get current stock
        final result = await txn.query('products',
            where: 'product_id = ?', whereArgs: [productId], limit: 1);
        if (result.isEmpty) throw Exception('Product not found: $productId');
        final currentStock = result.first['quantity'] as num;
        final newStock = currentStock - qty;
        if (newStock < 0) throw Exception('Insufficient stock for $productId');
        await txn.update('products', {'quantity': newStock},
            where: 'product_id = ?', whereArgs: [productId]);
      }
    });
  }

  /// Optimistic locking: try to update stock, fail if changed
  Future<bool> tryUpdateStock(String productId, int qtyChange,
      {num? expectedStock}) async {
    final db = await DatabaseHelper().database;
    return await db.transaction((txn) async {
      final result = await txn.query('products',
          where: 'product_id = ?', whereArgs: [productId], limit: 1);
      if (result.isEmpty) return false;
      final currentStock = result.first['quantity'] as num;
      if (expectedStock != null && currentStock != expectedStock) return false;
      final newStock = currentStock + qtyChange;
      if (newStock < 0) return false;
      await txn.update('products', {'quantity': newStock},
          where: 'product_id = ?', whereArgs: [productId]);
      return true;
    });
  }

  /// Audit trail placeholder (extend as needed)
  Future<void> logInventoryChange(String productId, int qtyChange,
      {String? reason, String? userId}) async {
    // Implement audit logging if needed
    if (kDebugMode) {
      print(
          'Inventory change: $productId, qty: $qtyChange, reason: $reason, user: $userId');
    }
  }

  /// Conflict resolution placeholder
  Future<void> resolveConflict(String productId) async {
    // Implement conflict resolution logic as needed
    if (kDebugMode) {
      print('Resolving inventory conflict for $productId');
    }
  }
}
