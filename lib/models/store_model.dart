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
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_name': storeName,
      'store_type': storeType.toJson(),
      'user_id': userId,
      'product_attributes': productAttributes?.map((e) => e.toJson()).toList(),
    };
  }
}
