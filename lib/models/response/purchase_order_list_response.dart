import 'package:mahaly/models/purchase_order_model.dart';

class PurchaseOrderListResponse {
  final List<PurchasesListItemModel> purchases;

  PurchaseOrderListResponse({required this.purchases});

  factory PurchaseOrderListResponse.fromJson(Map<String, dynamic> json) {
    var purchaseList = json['purchases'] as List;
    List<PurchasesListItemModel> purchases =
        purchaseList.map((i) => PurchasesListItemModel.fromJson(i)).toList();
    return PurchaseOrderListResponse(purchases: purchases);
  }
}
