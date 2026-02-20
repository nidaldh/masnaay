import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/const/store_status.dart';
import 'package:mahaly/models/country_model.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/models/area_model.dart';

class StoreModel {
  final int id;
  final String storeName;
  final StoreType storeType;
  final String userId;
  final bool enableChecks;
  final bool enableVendors;
  final bool enableExpenses;
  final bool enableCustomers;
  final bool enableCashTransactions;
  final bool enableProductAttributes;
  final bool enableWarehouse;
  final bool enableReservation;
  final bool enableProductTransformation; // Added
  final bool enableReturns; // Added
  final bool enableContactVisit; // Added
  final bool enableVariations; // Added
  final StoreStatus status; // Store status: active, pending, suspended, overdue
  final CountryModel? country;
  final CityModel? city;
  final AreaModel? area;

  StoreModel({
    required this.id,
    required this.storeName,
    required this.storeType,
    required this.userId,
    this.enableChecks = false,
    this.enableVendors = false,
    this.enableExpenses = false,
    this.enableCustomers = false,
    this.enableCashTransactions = false,
    this.enableProductAttributes = false,
    this.enableWarehouse = false,
    this.enableReservation = false,
    this.enableProductTransformation = false, // Added default value
    this.enableReturns = false, // Added default value
    this.enableContactVisit = false, // Added default value
    this.enableVariations = false, // Added default value
    this.status = StoreStatus.pending, // Default status for new stores
    this.country,
    this.city,
    this.area,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    final storeType2 = StoreTypeExtension.fromId(json['store_type']);

    // Parse nested location objects
    final country =
        json['country'] != null ? CountryModel.fromJson(json['country']) : null;
    final city = json['city'] != null ? CityModel.fromJson(json['city']) : null;
    final area = json['area'] != null ? AreaModel.fromJson(json['area']) : null;

    // Parse feature flags from new format or fall back to old columns
    Map<String, dynamic>? featureFlags;
    if (json['feature_flags'] is Map) {
      featureFlags = json['feature_flags'] as Map<String, dynamic>;
    } else if (json['feature_flags'] is List) {
      featureFlags = {};
      for (var item in (json['feature_flags'] as List)) {
        if (item is Map && item.containsKey('feature_key')) {
          featureFlags[item['feature_key']] = item['is_enabled'];
        }
      }
    }

    // Helper function to get feature flag value with fallback
    bool getFeatureFlag(String key, {bool defaultValue = false}) {
      // First try new feature_flags object format
      if (featureFlags != null && featureFlags.containsKey(key)) {
        return featureFlags[key] == true;
      }
      // Fallback to old column format
      final oldKey = 'enable_$key';
      return json[oldKey] == true || (json[oldKey] is int && json[oldKey] == 1);
    }

    return StoreModel(
      id: json['id'],
      storeName: json['store_name'],
      storeType: storeType2,
      userId: json['user_id'],
      enableChecks: getFeatureFlag('checks'),
      enableVendors: getFeatureFlag('vendors'),
      enableExpenses: getFeatureFlag('expenses'),
      enableCustomers: getFeatureFlag('customers'),
      enableCashTransactions: getFeatureFlag('cash_transactions'),
      enableProductAttributes: getFeatureFlag('product_attributes'),
      enableWarehouse: getFeatureFlag('warehouse'),
      enableReservation: getFeatureFlag('reservation'),
      enableProductTransformation: getFeatureFlag('product_transformation'),
      enableReturns: getFeatureFlag('returns'),
      enableContactVisit: getFeatureFlag('visits'),
      enableVariations: getFeatureFlag('variations'),
      status: json['status'] != null
          ? StoreStatus.fromString(json['status'])
          : StoreStatus.pending, // Added with default fallback
      country: country,
      city: city,
      area: area,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_name': storeName,
      'store_type': storeType.toJson(),
      'user_id': userId,
      // New feature_flags format (preferred)
      'feature_flags': {
        'checks': enableChecks,
        'vendors': enableVendors,
        'expenses': enableExpenses,
        'customers': enableCustomers,
        'cash_transactions': enableCashTransactions,
        'product_attributes': enableProductAttributes,
        'warehouse': enableWarehouse,
        'reservation': enableReservation,
        'product_transformation': enableProductTransformation,
        'returns': enableReturns,
        'visits': enableContactVisit,
        'variations': enableVariations,
      },
      // Keep old columns for backward compatibility during transition
      'enable_checks': enableChecks,
      'enable_vendors': enableVendors,
      'enable_expenses': enableExpenses,
      'enable_customers': enableCustomers,
      'enable_cash_transactions': enableCashTransactions,
      'enable_product_attributes': enableProductAttributes,
      'enable_warehouse': enableWarehouse,
      'enable_reservation': enableReservation,
      'enable_product_transformation': enableProductTransformation,
      'enable_returns': enableReturns,
      'enable_visits': enableContactVisit,
      'enable_variations': enableVariations,
      'status': status.value,
      'country': country?.toJson(),
      'city': city?.toJson(),
      'area': area?.toJson(),
    };
  }

  // Status helper methods
  /// Check if store is active and operational
  bool get isActive => status.isActive;

  /// Check if store is pending review
  bool get isPending => status.isPending;

  /// Check if store is suspended
  bool get isSuspended => status.isSuspended;

  /// Check if store is overdue on payments
  bool get isOverdue => status.isOverdue;

  /// Check if store can perform operations (active only)
  bool get canOperate => status.canOperate;

  /// Check if store is in a problematic state
  bool get hasIssues => status.hasIssues;

  /// Check if a specific feature is enabled (type-safe helper method)
  bool isFeatureEnabled(String feature) {
    switch (feature) {
      case 'checks':
        return enableChecks;
      case 'vendors':
        return enableVendors;
      case 'expenses':
        return enableExpenses;
      case 'customers':
        return enableCustomers;
      case 'cash_transactions':
        return enableCashTransactions;
      case 'product_attributes':
        return enableProductAttributes;
      case 'warehouse':
        return enableWarehouse;
      case 'reservation':
        return enableReservation;
      case 'product_transformation':
        return enableProductTransformation;
      case 'returns':
        return enableReturns;
      case 'visits':
        return enableContactVisit;
      case 'variations':
        return enableVariations;
      default:
        return false;
    }
  }
}
