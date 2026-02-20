import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/controllers/sales_controller.dart';
import 'package:mahaly/screens/car_wash/car_wash_sales_widget.dart';
import 'package:mahaly/screens/resto/resto_sales_widget.dart';
import 'package:mahaly/screens/retail_shop/retail_shop_sales_screen.dart';
import 'package:mahaly/screens/tires_and_repairs_shop/tires_and_repairs_sales_widget.dart';
import 'package:mahaly/utils/user_manager.dart';

import 'base_screen.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final salesController = Get.put(SalesController());
    Get.put(CustomerController());

    return BaseScreen(
      title: "المبيعات",
      actions: [
        //click to show discount field
        IconButton(
          icon: const Icon(Icons.discount_outlined),
          onPressed: () {
            salesController.toggleDiscountField();
          },
        ),
      ],
      body: UserManager.store!.storeType == StoreType.tiresAndRepairs
          ? const TiresAndRepairsSalesWidget()
          : UserManager.store!.storeType == StoreType.carWash
              ? const CarWashSalesWidget()
              : UserManager.store!.storeType == StoreType.restaurant
                  ? const RestaurantSalesWidget() // Add this line
                  : const RetailShopSalesWidget(),
    );
  }
}
