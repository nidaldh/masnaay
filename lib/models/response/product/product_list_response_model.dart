import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/models/product/car_wash_product_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/resto_product_model.dart';
import 'package:mahaly/models/product/retail_shop_product_model.dart';
import 'package:mahaly/models/product/tires_and_repairs_product_model.dart';
import 'package:mahaly/utils/user_manager.dart';

class ProductListResponseModel {
  final List<ProductModel> products;

  ProductListResponseModel({required this.products});

  factory ProductListResponseModel.fromJson(Map<String, dynamic> json) {
    final store = UserManager.store;
    final storeType = store?.storeType;

    return ProductListResponseModel(
      products: (json['products'] as List).map((product) {
        if (storeType == StoreType.retailShop) {
          return RetailShopProductModel.fromJson(product);
        } else if (storeType == StoreType.carWash) {
          return CarWashProductModel.fromJson(product);
        } else if (storeType == StoreType.restaurant) {
          return RestaurantProductModel.fromJson(product);
        }

        return TiresAndRepairsProductModel.fromJson(product);
      }).toList(),
    );
  }
}
