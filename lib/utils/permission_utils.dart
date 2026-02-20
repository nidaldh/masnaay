import 'package:mahaly/models/store_model.dart';

class PermissionUtils {
  static bool isPermissionKeyAllowedByStoreFeatures(
      String permissionKey, StoreModel? currentStore) {
    if (currentStore == null) {
      // If there's no store context, and the permission is feature-gated, deny it.
      // If it's not feature-gated, it might still be allowed.
      // This depends on how strict you want to be if store info is missing.
      // For now, let's assume if store is null, features are "off".
      if (permissionKey.contains('check_') ||
          permissionKey.contains('vendors.') ||
          permissionKey.contains('expense.') ||
          permissionKey.contains('customers.') ||
          permissionKey.contains('cash.') ||
          permissionKey.contains('product_attributes.') ||
          permissionKey.contains('warehouse.') ||
          permissionKey.contains('product_reservation.') ||
          permissionKey.contains('product_transformation.')) {
        return false;
      }
      return true; // Not a store-gated permission or default to allow if not explicitly gated
    }

    if (permissionKey.contains('check_')) {
      return currentStore.enableChecks;
    }
    if (permissionKey.contains('vendors.')) {
      return currentStore.enableVendors;
    }
    if (permissionKey.contains('expense.')) {
      return currentStore.enableExpenses;
    }
    if (permissionKey.contains('customers.')) {
      return currentStore.enableCustomers;
    }
    if (permissionKey.contains('cash.')) {
      return currentStore.enableCashTransactions;
    }

    if (permissionKey.contains('product_attributes')) {
      return currentStore.enableProductAttributes;
    }
    if (permissionKey.contains('warehouse.')) {
      return currentStore.enableWarehouse;
    }
    if (permissionKey.contains('product_reservation.')) {
      return currentStore.enableReservation;
    }
    if (permissionKey.contains('product_transformation.')) {
      return currentStore.enableProductTransformation;
    }

    return true;
  }
}
