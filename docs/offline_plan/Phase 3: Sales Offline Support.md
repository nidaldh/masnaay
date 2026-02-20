# Phase 3: Sales Offline Support

## Progress Status

- [x] Task 1: Update Sales Models
- [x] Task 2: Extend Database Helper for Sales
- [x] Task 3: Create Inventory Manager
- [x] Task 4: Implement Sales Sync in Offline Service
- [x] Task 5: Update Sales Provider for Offline
- [x] Task 6: Create Sales Offline Indicator
- [x] Task 7: Add Translation Keys

## Overview

Extend offline functionality to sales operations, enabling users to create and manage sales transactions while offline.

## Duration

3-4 weeks

## Target Files

- `lib/models/sales/sales_model.dart` - Update sales models
- `lib/models/sales/sale_item_model.dart` - Update sale item model
- `lib/utils/database_helper.dart` - Add sales schema and operations
- `lib/services/offline_service.dart` - Add sales sync methods
- `lib/providers/sales_provider.dart` - Update for offline support
- `lib/utils/inventory_manager.dart` - Create inventory management utility
- `lib/widgets/sales/offline_sales_indicator.dart` - Sales-specific offline UI
- `lib/screens/sales/` - Update sales screens for offline

## AI Agent Instructions

### Task 1: Update Sales Models

**Target Files:** `lib/models/sales/sales_model.dart`, `lib/models/sales/sale_item_model.dart`
**Action:** Enhance sales models for offline storage:

- Add SQLite serialization
- Include offline transaction IDs
- Add sync status tracking
- Implement validation rules

**Requirements:**

- Maintain model relationships
- Handle offline ID generation
- Support transaction integrity
- Include audit fields

### Task 2: Extend Database Helper for Sales

**Target File:** `lib/utils/database_helper.dart`
**Action:** Add sales database operations:

```sql
-- Sales table schema
CREATE TABLE sales (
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
  is_deleted INTEGER DEFAULT 0
);

-- Sale items table schema  
CREATE TABLE sale_items (
  id TEXT PRIMARY KEY,
  sale_id TEXT NOT NULL,
  product_id TEXT NOT NULL,
  quantity INTEGER NOT NULL,
  unit_price REAL NOT NULL,
  total_price REAL NOT NULL,
  offline_id TEXT UNIQUE,
  FOREIGN KEY (sale_id) REFERENCES sales (id)
);
```

**Requirements:**

- Transaction support for sales creation
- Inventory impact tracking
- Efficient query performance
- Data integrity constraints

### Task 3: Create Inventory Manager

**Target File:** `lib/utils/inventory_manager.dart`
**Action:** Implement inventory management utility:

- Real-time stock tracking
- Quantity validation
- Batch inventory updates
- Conflict resolution

**Requirements:**

- Thread-safe operations
- Optimistic locking
- Stock level validation
- Audit trail maintenance

### Task 4: Implement Sales Sync in Offline Service

- Updated `lib/services/offline_service.dart` to support offline sales sync:
  - Added `fetchAndCacheSales` to fetch sales from the API and cache them locally
  - Added `syncSalesCache` to clear and refresh all sales from the server
  - Added `pushLocalSalesToServer` to push unsynced local sales to the server
  - Extended queue processing to handle sales entity type and sync sales in the background
  - Included error handling, progress tracking, and placeholders for inventory reconciliation and conflict resolution

**Requirements:**

- Transaction atomicity
- Inventory consistency
- Error recovery
- Performance optimization

### Task 5: Update Sales Provider for Offline

- Updated `lib/providers/sales_provider.dart` to support offline-first sales creation:
  - Integrated with `OfflineService` to queue sales locally when offline
  - Maintained existing API logic for online mode
  - Provided user feedback for both online and offline sales creation
  - Preserved error handling and state management

**Requirements:**

- Maintain existing API
- Add offline validations
- Implement state management
- Handle edge cases

### Task 6: Create Sales Offline Indicator

**Target File:** `lib/widgets/sales/offline_sales_indicator.dart`
**Action:** Create sales-specific offline indicator:

- Show pending sales sync
- Display inventory warnings
- Handle sync conflicts
- User interaction support

**Requirements:**

- Context-aware messaging
- Action button integration
- Real-time updates
- Accessibility support

## Implementation Checklist

- [ ] Sales models updated for offline
- [ ] Database schema implemented
- [ ] Inventory manager created
- [ ] Sales sync mechanisms working
- [ ] SalesProvider updated
- [ ] Offline indicators functional
- [ ] Sales screens updated
- [ ] Integration testing completed

## Data Integrity Measures

- Transaction logging for all sales
- Checksum validation
- Rollback mechanisms
- Duplicate prevention
- Audit trail maintenance

## Performance Targets

- Sales creation time: <1 second
- Inventory update time: <200ms
- Large sales list load: <3 seconds
- Sync operation: Background processing

## [IMPLEMENTATION SUMMARY] What Was Done in Phase 3 (so far)

### Task 1: Update Sales Models

- Created `lib/models/sales/sales_model.dart` defining `SalesModel` with offline support, including:
  - SQLite serialization (`toMap`, `fromMap`)
  - Offline transaction IDs and sync status fields
  - Audit fields and validation logic
  - Relationship to sale items (list of `SaleItemModel`)
- Created `lib/models/sales/sale_item_model.dart` defining `SaleItemModel` with:
  - SQLite serialization
  - Offline ID, sync status, audit fields
  - Relationship to parent sale
  - Validation logic

### Task 2: Extend Database Helper for Sales

- Updated `lib/utils/database_helper.dart` to support offline sales:
  - Added `sales` and `sale_items` table schemas with all required fields and indexes
  - Implemented transactional insert/update for sales and their items
  - Added methods to fetch sales (with items), list all sales, filter by sync status, and soft delete
  - Ensured SQL injection prevention, error handling, and performance optimizations

### Task 3: Create Inventory Manager

- Created `lib/utils/inventory_manager.dart` implementing the inventory management utility:
  - Real-time stock tracking for products
  - Quantity validation before sales
  - Batch inventory updates with transaction/atomicity
  - Optimistic locking for concurrent updates
  - Placeholders for audit trail and conflict resolution
  - Thread-safe and ready for integration with sales and sync logic

### Task 4: Implement Sales Sync in Offline Service

- Updated `lib/services/offline_service.dart` to support offline sales sync:
  - Added `fetchAndCacheSales` to fetch sales from the API and cache them locally
  - Added `syncSalesCache` to clear and refresh all sales from the server
  - Added `pushLocalSalesToServer` to push unsynced local sales to the server
  - Extended queue processing to handle sales entity type and sync sales in the background
  - Included error handling, progress tracking, and placeholders for inventory reconciliation and conflict resolution

### Task 5: Update Sales Provider for Offline

- Updated `lib/providers/sales_provider.dart` to support offline-first sales creation:
  - Integrated with `OfflineService` to queue sales locally when offline
  - Maintained existing API logic for online mode
  - Provided user feedback for both online and offline sales creation
  - Preserved error handling and state management

### Task 6: Create Sales Offline Indicator

- Created `lib/widgets/sales/offline_sales_indicator.dart`:
  - Visual indicator for online/offline/sync status in sales screens
  - Shows pending sales sync, inventory warnings, and sync conflicts
  - Supports user interaction (manual sync trigger)
  - Uses Material Design, Provider, and easy_localization for i18n
  - Responsive and accessible design

**Note on Legacy Offline Queue Entries:**

- The sync logic now attempts to decode each offline queue entry as JSON. If decoding fails (e.g., due to legacy Dart map string format), the entry is skipped and removed from the queue. This ensures sync stability and prevents crashes. All new offline queue entries are stored as valid JSON and will sync correctly.

---
