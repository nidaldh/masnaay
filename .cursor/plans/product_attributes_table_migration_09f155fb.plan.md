---
name: Product Attributes Table Migration
overview: Create a dedicated `product_attributes` table to replace JSON storage in `stores` table, migrate existing data, and update all related code to use the new table structure while maintaining backward compatibility.
todos:
  - id: create-table-migration
    content: Create migration file to create product_attributes table with all required columns, indexes, and foreign keys
    status: completed
  - id: create-model
    content: Create ProductAttribute model with relationships, scopes, and casts
    status: completed
    dependencies:
      - create-table-migration
  - id: create-data-migration
    content: Create data migration to move attributes from JSON column to new table
    status: completed
    dependencies:
      - create-table-migration
      - create-model
  - id: update-store-model
    content: Update StoreModel to add productAttributes relationship and helper methods
    status: completed
    dependencies:
      - create-model
  - id: update-store-controller
    content: Update StoreController to use new table for create/update operations and include relationship in responses
    status: completed
    dependencies:
      - update-store-model
  - id: update-frontend-model
    content: Update Flutter StoreModel to handle both JSON and relationship formats during transition
    status: completed
    dependencies:
      - update-store-controller
  - id: test-migration
    content: Test migration, API responses, and frontend compatibility
    status: completed
    dependencies:
      - update-frontend-model
---

# Product Attributes Table Migration Plan

## Overview

Migrate product attributes from JSON column in `stores` table to a dedicated `product_attributes` table for better querying, indexing, and variation support.

## Current State

- Product attributes stored as JSON in `stores.product_attributes` column
- Updated via `POST /api/stores/{id}/product-attributes` endpoint
- StoreModel casts `product_attributes` to array
- Frontend expects attributes in store response

## Migration Steps

### Phase 1: Create New Table Structure

#### 1.1 Create Migration File

**File:** `database/migrations/XXXX_XX_XX_XXXXXX_create_product_attributes_table.php`

- Create `product_attributes` table with columns:
  - `id` (bigint, primary key)
  - `store_id` (bigint, foreign key to stores)
  - `key` (string, unique per store)
  - `name` (string)
  - `type` (enum: text, double, integer, dropdown, boolean, date)
  - `is_mandatory` (boolean, default false)
  - `is_filterable` (boolean, default false)
  - `show_in_table` (boolean, default false)
  - `show_in_mobile` (boolean, default false)
  - `show_in_invoice` (boolean, default false)
  - `is_variation_attribute` (boolean, default false) - NEW for variations
  - `sort_order` (integer, default 0)
  - `created_at`, `updated_at` (timestamps)
- Add indexes:
  - `store_id`
  - `store_id + is_variation_attribute` (composite)
  - `store_id + is_filterable` (composite)
- Add unique constraint: `(store_id, key)`
- Add foreign key: `store_id` → `stores.id` (onDelete: cascade)

#### 1.2 Create ProductAttribute Model

**File:** `app/Models/Product/ProductAttribute.php`

- Extend Eloquent Model
- Set table name: `product_attributes`
- Define fillable fields
- Add casts for booleans and integers
- Add relationship: `belongsTo(StoreModel::class)`
- Add scopes:
  - `variationAttributes()` - where is_variation_attribute = true
  - `filterable()` - where is_filterable = true
  - `ordered()` - order by sort_order, then name

### Phase 2: Data Migration

#### 2.1 Create Data Migration

**File:** `database/migrations/XXXX_XX_XX_XXXXXX_migrate_product_attributes_from_json.php`

- Query all stores with non-empty `product_attributes` JSON
- For each store:
  - Parse JSON array
  - Validate structure
  - Create ProductAttribute records:
    - Map `key` → `key`
    - Map `name` → `name`
    - Map `type` → `type`
    - Map `isMandatory` → `is_mandatory` (default false)
    - Map `isFilterable` → `is_filterable` (default false)
    - Map `showInTable` → `show_in_table` (default false)
    - Map `showInMobile` → `show_in_mobile` (default false)
    - Map `showInInvoice` → `show_in_invoice` (default false)
    - Set `is_variation_attribute` → false (default for existing)
    - Set `sort_order` → array index
    - Set `store_id` → store id
- Handle edge cases:
  - Empty/null JSON
  - Invalid JSON structure
  - Missing required fields (use defaults)
- Add rollback method (optional - can delete migrated records)

### Phase 3: Update Backend Models

#### 3.1 Update StoreModel

**File:** `app/Models/StoreModel.php`

- Add relationship method: `productAttributes()` - hasMany(ProductAttribute::class)
- Keep `product_attributes` in fillable temporarily (for backward compatibility)
- Keep `product_attributes` cast temporarily (for backward compatibility)
- Add helper methods:
  - `getVariationAttributes()` - returns variation attributes
  - `getFilterableAttributes()` - returns filterable attributes
- Update `toArray()` or add accessor to include `product_attributes` from relationship for API responses

#### 3.2 Update StoreController

**File:** `app/Http/Controllers/StoreController.php`

- Update `updateAttributes()` method:
  - Delete existing ProductAttribute records for store
  - Create new ProductAttribute records from request
  - Return attributes from relationship (not JSON column)
- Update `index()` and `show()` methods:
  - Eager load `productAttributes` relationship
  - Ensure response includes attributes from relationship
- Keep backward compatibility: Check if relationship exists, fallback to JSON if needed

### Phase 4: Update API Responses

#### 4.1 Create Resource Class (Optional but Recommended)

**File:** `app/Http/Resources/StoreResource.php`

- Transform StoreModel to include `product_attributes` from relationship
- Format attributes consistently
- Handle both old (JSON) and new (relationship) formats during transition

#### 4.2 Update Store Responses

- Ensure all store endpoints return `product_attributes` from relationship
- Maintain same JSON structure for frontend compatibility
- Test API responses match expected format

### Phase 5: Frontend Compatibility

#### 5.1 Update StoreModel (Flutter)

**File:** `lib/models/store_model.dart`

- Update `fromJson()` to handle both formats:
  - Primary: Read from `product_attributes` relationship (array)
  - Fallback: Read from `product_attributes` JSON field (during migration)
- Ensure ProductAttribute model supports `isVariationAttribute` field
- Test parsing works with both formats

### Phase 6: Cleanup (Optional - After Verification)

#### 6.1 Remove JSON Column (Future Migration)

- After confirming all systems use new table:
  - Create migration to remove `product_attributes` column from `stores` table
  - Remove from StoreModel fillable and casts
  - Update documentation

## Implementation Details

### Migration Data Mapping

```php
// JSON structure → Table columns
[
  'key' => 'key',
  'name' => 'name', 
  'type' => 'type',
  'isMandatory' => 'is_mandatory',
  'isFilterable' => 'is_filterable',
  'showInTable' => 'show_in_table',
  'showInMobile' => 'show_in_mobile',
  'showInInvoice' => 'show_in_invoice',
  'isVariationAttribute' => 'is_variation_attribute' // NEW, default false
]
```

### API Response Format

Maintain same structure:

```json
{
  "id": 1,
  "store_name": "My Store",
  "product_attributes": [
    {
      "key": "size",
      "name": "الحجم",
      "type": "dropdown",
      "isMandatory": true,
      "isFilterable": true,
      "showInTable": true,
      "showInMobile": true,
      "showInInvoice": false,
      "isVariationAttribute": false
    }
  ]
}
```

## Testing Checklist

- [ ] Migration runs successfully
- [ ] All existing attributes migrated correctly
- [ ] New attributes can be created via API
- [ ] Attributes can be updated via API
- [ ] Store API responses include attributes
- [ ] Frontend can parse attributes correctly
- [ ] No data loss during migration
- [ ] Foreign key constraints work
- [ ] Indexes improve query performance
- [ ] Variation attributes can be filtered

## Rollback Plan

- Keep JSON column during transition period
- Migration can be rolled back (deletes new table records)
- Code supports both formats during transition
- Can revert to JSON if issues arise

## Files to Create/Modify

**New Files:**

- `database/migrations/XXXX_create_product_attributes_table.php`
- `database/migrations/XXXX_migrate_product_attributes_from_json.php`
- `app/Models/Product/ProductAttribute.php`
- `app/Http/Resources/StoreResource.php` (optional)

**Modified Files:**

- `app/Models/StoreModel.php`
- `app/Http/Controllers/StoreController.php`
- `lib/models/store_model.dart` (Flutter)
- `lib/models/product/product_attributes.dart` (Flutter - add isVariationAttribute)

## Success Criteria

1. All existing product attributes successfully migrated to new table
2. API endpoints return attributes from relationship
3. Frontend continues to work without changes
4. New variation attribute field available
5. Better querying capabilities for variations
6. No downtime or data loss