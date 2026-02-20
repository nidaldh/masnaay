import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/common.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/screens/common_home_screen.dart';
import 'package:mahaly/screens/retail_shop/retail_shop_product_list.dart';
import 'package:mahaly/screens/retail_shop/retail_shop_product_table.dart';
import 'package:mahaly/utils/user_manager.dart';

class RetailShopHomeScreen extends StatelessWidget {
  const RetailShopHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = isMobileDevice(context);
    final fontSize = isMobile ? 14.0 : 18.0;
    final screenWidth = MediaQuery.of(context).size.width;

    return CommonHomeScreen(
      storeName: UserManager.store?.storeName ?? '*********',
      userEmail: '',
      productList: isMobile
          ? const RetailShopProductList()
          : RetailShopProductTable(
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
            if (UserManager.store!.storeType != StoreType.tiresAndRepairs)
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
