import 'package:flutter/material.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/screens/car_wash/car_wash_home_screen.dart';
import 'package:mahaly/screens/resto/resto_home_screen.dart';
import 'package:mahaly/screens/retail_shop/product_list_home_screen.dart';
import 'package:mahaly/utils/user_manager.dart';

/// Mobile layout for the HomeScreen
class MobileHomeScreen extends StatelessWidget {
  const MobileHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storeType = UserManager.store!.storeType;
    return const MobileProductListScreen();

    switch (storeType) {
      case StoreType.carWash:
        return const CarWashHomeScreen();
      case StoreType.restaurant:
        return const RestaurantHomeScreen();
      default:
        return const MobileProductListScreen();
    }
  }
}
