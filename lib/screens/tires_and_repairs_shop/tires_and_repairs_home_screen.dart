import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/const/common.dart';
import 'package:stocktaking/const/store_type.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/screens/common_home_screen.dart';
import 'package:stocktaking/screens/tires_and_repairs_shop/tires_and_repairs_product_list.dart';
import 'package:stocktaking/screens/tires_and_repairs_shop/tires_and_repairs_product_table.dart';

class TiresAndRepairsHomeScreen extends StatelessWidget {
  final authController = Get.find<AuthController>();

  TiresAndRepairsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = isMobileDevice(context);
    final fontSize = isMobile ? 14.0 : 18.0;
    final screenWidth = MediaQuery.of(context).size.width;

    return CommonHomeScreen(
      storeName: authController.storeName,
      userEmail: authController.auth.currentUser?.email ?? '',
      productList: isMobile
          ? const TiresAndRepairsProductList()
          : TiresAndRepairsProductTable(
              fontSize: fontSize,
              screenWidth: screenWidth,
            ),
      buildFilters: _buildFilters,
      isMobile: isMobile,
    );
  }

  Widget _buildFilters(BuildContext context) {
    return GetBuilder<ProductController>(
      id: 'filters',
      builder: (productController) {
        return Flex(
          direction: isMobileDevice(context) ? Axis.vertical : Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (authController.storeType != StoreType.tiresAndRepairs)
              Flexible(
                child: DropdownButtonFormField<String?>(
                  decoration: InputDecoration(
                    labelText: 'فرز حسب الموقع',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  value: productController.selectedLocation,
                  onChanged: (newValue) {
                    productController.searchProductsByLocation(newValue);
                  },
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('الكل'),
                    ),
                    ...productController.locations.map(
                      (location) {
                        return DropdownMenuItem<String>(
                          value: location,
                          child: Text(location),
                        );
                      },
                    ),
                  ],
                ),
              ),
            const SizedBox(
              height: 20,
              width: 20,
            ),
            if (productController.statuses.isNotEmpty)
              Flexible(
                child: DropdownButtonFormField<String?>(
                  decoration: InputDecoration(
                    labelText: 'فرز حسب الحالة',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  value: productController.selectedStatus,
                  onChanged: (newValue) =>
                      productController.filterProductsByStatus(newValue),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('الكل'),
                    ),
                    ...productController.statuses.map(
                      (status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status),
                        );
                      },
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20, width: 20),
            Flexible(
              child: CheckboxListTile(
                title: const Text('فرز الكمية صفر'),
                value: productController.filterZeroQuantity,
                onChanged: (value) {
                  productController.toggleZeroQuantityFilter(value!);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
