import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/const/store_type.dart';
import 'package:stocktaking/controllers/customer_controller.dart';
import 'package:stocktaking/controllers/sales_controller.dart';
import 'package:stocktaking/screens/retail_shop/retail_shop_sales_screen.dart';
import 'package:stocktaking/screens/tires_and_repairs_shop/tires_and_repairs_sales_widget.dart';

import 'base_screen.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final salesController = Get.put(SalesController());
    Get.put(CustomerController());

    return BaseScreen(
      title: "المبيعات",
      actions: [
        //click to show discount field
        IconButton(
          icon: const Icon(Icons.discount_outlined),
          onPressed: () {
            //show discount field
            salesController.toggleDiscountField();
          },
        ),
      ],
      body: authController.storeType == StoreType.tiresAndRepairs
          ? const TiresAndRepairsSalesWidget()
          : const RetailShopSalesScreen(),
    );
  }
}
