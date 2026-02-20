import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/screens/car_wash/car_wash_home_screen.dart';
import 'package:mahaly/screens/retail_shop/retail_shop_home_screen.dart';
import 'package:mahaly/screens/tires_and_repairs_shop/tires_and_repairs_home_screen.dart';
import 'package:mahaly/utils/user_manager.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storeType = UserManager.store!.storeType;
    Get.put<ProductController>(ProductController());
    return storeType == StoreType.tiresAndRepairs
        ? const TiresAndRepairsHomeScreen()
        : storeType == StoreType.retailShop
            ? const RetailShopHomeScreen()
            : const CarWashHomeScreen();
  }
}
