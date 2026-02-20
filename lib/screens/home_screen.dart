import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/const/store_type.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/screens/retail_shop/retail_shop_home_screen.dart';
import 'package:stocktaking/screens/tires_and_repairs_shop/tires_and_repairs_home_screen.dart';

class HomeScreen extends StatelessWidget {
  final authController = Get.find<AuthController>();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return authController.storeType == StoreType.tiresAndRepairs
        ? TiresAndRepairsHomeScreen()
        : RetailShopHomeScreen();
  }
}
