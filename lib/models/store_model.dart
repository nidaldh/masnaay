import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/const/store_status.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/models/country_model.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/models/area_model.dart';

class StoreModel {
  final int id;
  final String storeName;
  final StoreType storeType;
  final String userId;
  List<ProductAttribute>? productAttributes;
  List<ProductAttribute> filterableAttributes = [];
  List<ProductAttribute> mobileAttributes = [];
  List<ProductAttribute> tableAttributes = [];
  List<ProductAttribute> invoiceAttributes = [];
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
  final StoreStatus status; // Store status: active, pending, suspended, overdue
  final CountryModel? country;
  final CityModel? city;
  final AreaModel? area;

  StoreModel({
    required this.id,
    required this.storeName,
    required this.storeType,
    required this.userId,
    this.productAttributes,
    this.filterableAttributes = const [],
    this.mobileAttributes = const [],
    this.tableAttributes = const [],
    this.invoiceAttributes = const [],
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
    this.status = StoreStatus.pending, // Default status for new stores
    this.country,
    this.city,
    this.area,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    final storeType2 = StoreTypeExtension.fromId(json['store_type']);
    final productAttributes = ((json['product_attributes'] as List<dynamic>?)
        ?.map((e) => ProductAttribute.fromJson(e))
        .toList());
    final filterableAttributes = (productAttributes ?? [])
        .where((element) => element.isFilterable)
        .toList();
    final mobileAttributes = (productAttributes ?? [])
        .where((element) => element.showInMobile)
        .toList();
    final tableAttributes = (productAttributes ?? [])
        .where((element) => element.showInTable)
        .toList();

    final invoiceAttributes = (productAttributes ?? [])
        .where((element) => element.showInInvoice)
        .toList();

    // Parse nested location objects
    final country =
        json['country'] != null ? CountryModel.fromJson(json['country']) : null;
    final city = json['city'] != null ? CityModel.fromJson(json['city']) : null;
    final area = json['area'] != null ? AreaModel.fromJson(json['area']) : null;

    return StoreModel(
      id: json['id'],
      storeName: json['store_name'],
      storeType: storeType2,
      userId: json['user_id'],
      productAttributes: productAttributes,
      filterableAttributes: filterableAttributes,
      mobileAttributes: mobileAttributes,
      tableAttributes: tableAttributes,
      invoiceAttributes: invoiceAttributes,
      enableChecks: json['enable_checks'] ?? false,
      enableVendors: json['enable_vendors'] ?? false,
      enableExpenses: json['enable_expenses'] ?? false,
      enableCustomers: json['enable_customers'] ?? false,
      enableCashTransactions: json['enable_cash_transactions'] ?? false,
      enableProductAttributes: json['enable_product_attributes'] ?? false,
      enableWarehouse: json['enable_warehouse'] ?? false,
      enableReservation: json['enable_reservation'] ?? false,
      enableProductTransformation:
          json['enable_product_transformation'] ?? false, // Added
      enableReturns: json['enable_returns'] ?? false, // Added
      enableContactVisit: json['enable_visits'] ?? false, // Added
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
      'product_attributes': productAttributes?.map((e) => e.toJson()).toList(),
      'enable_checks': enableChecks,
      'enable_vendors': enableVendors,
      'enable_expenses': enableExpenses,
      'enable_customers': enableCustomers,
      'enable_cash_transactions': enableCashTransactions,
      'enable_product_attributes': enableProductAttributes,
      'enable_warehouse': enableWarehouse,
      'enable_reservation': enableReservation,
      'enable_product_transformation': enableProductTransformation, // Added
      'enable_returns': enableReturns, // Added
      'enable_visits': enableContactVisit, // Added
      'status': status.value, // Added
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
}

///todo: just add jordan city and make the user enter the address manually
