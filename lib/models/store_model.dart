import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/models/product/product_attributes.dart';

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
      enableChecks: json['enable_checks'] ?? true,
      enableVendors: json['enable_vendors'] ?? true,
      enableExpenses: json['enable_expenses'] ?? true,
      enableCustomers: json['enable_customers'] ?? true,
      enableCashTransactions: json['enable_cash_transactions'] ?? true,
      enableProductAttributes: json['enable_product_attributes'] ?? true,
      enableWarehouse: json['enable_warehouse'] ?? true,
      enableReservation: json['enable_reservation'] ?? true,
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
    };
  }
}
