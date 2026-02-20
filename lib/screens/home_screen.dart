import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/screens/car_wash/car_wash_home_screen.dart';
import 'package:mahaly/screens/resto/resto_home_screen.dart';
import 'package:mahaly/screens/retail_shop/retail_shop_home_screen.dart';
import 'package:mahaly/screens/tires_and_repairs_shop/tires_and_repairs_home_screen.dart';
import 'package:mahaly/utils/user_manager.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storeType = UserManager.store!.storeType;
    Get.put<ProductController>(ProductController());

    switch (storeType) {
      case StoreType.tiresAndRepairs:
        return const TiresAndRepairsHomeScreen();
      case StoreType.retailShop:
        return const RetailShopHomeScreen();
      case StoreType.carWash:
        return const CarWashHomeScreen();
      case StoreType.restaurant:
        return const RestaurantHomeScreen();
      default:
        return const Center(child: Text('Unknown store type'));
    }
  }
}
