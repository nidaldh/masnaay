import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stocktaking/const/common.dart';
import 'package:stocktaking/const/store_type.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/screens/base_screen.dart';
import 'package:stocktaking/screens/product_form_screen.dart';
import 'package:stocktaking/screens/retail_shop/retail_shop_product_list.dart';
import 'package:stocktaking/screens/retail_shop/retail_shop_product_table.dart';
import 'package:stocktaking/screens/sales_report_screen.dart';
import 'package:stocktaking/screens/sales_screen.dart';
import 'package:stocktaking/screens/tires_and_repairs_shop/tires_and_repairs_product_list.dart';
import 'package:stocktaking/screens/tires_and_repairs_shop/tires_and_repairs_product_table.dart';

class HomeScreen extends StatelessWidget {
  final TextEditingController searchController = TextEditingController();
  final productController = Get.put(ProductController());
  final authController = Get.find<AuthController>();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: authController.storeName,
      body: Column(
        children: [
          _buildSearchAndFilters(context),
          const SizedBox(height: 20),
          _buildProductList(context, productController),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline_rounded),
          onPressed: () {
            _showProductInfoDialog(context);
          },
        ),
      ],
      drawer: _buildDrawer(context),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () => Get.to(() => const ProductFormScreen()),
          heroTag: null,
          child: const Icon(Icons.add),
        ),
        const SizedBox(height: 10),
        FloatingActionButton(
          onPressed: () => Get.to(() => const SalesScreen()),
          backgroundColor: Colors.orange,
          heroTag: null,
          child: const Icon(Icons.shopping_cart),
        ),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.blueGrey),
            child: Column(
              children: [
                Text(
                  authController.storeName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  authController.auth.currentUser?.email ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          // ListTile(
          //   leading: const Icon(Icons.refresh),
          //   title: const Text('تحديث'),
          //   onTap: () {
          //     searchController.clear();
          //     productController.refreshProducts();
          //     Navigator.of(context).pop();
          //   },
          // ),
          // const Divider(thickness: 1, color: Colors.blueGrey),
          // ListTile(
          //   leading: const Icon(Icons.download),
          //   title: const Text('export'),
          //   onTap: () {
          //     productController.exportProductsToExcel();
          //   },
          // ),
          // const Divider(thickness: 1, color: Colors.blueGrey),
          ListTile(
            leading: const Icon(Icons.assessment),
            title: const Text('تقرير المبيعات'),
            onTap: () {
              Get.to(() => const SalesReportScreen());
            },
          ),
          const Divider(thickness: 1, color: Colors.blueGrey),
          ListTile(
            title: const Text('المتجر'),
            subtitle: Text(
              authController.storeType == StoreType.tiresAndRepairs
                  ? 'محل إطارات'
                  : 'محل بيع بالتجزئة',
            ),
          ),
          const Divider(thickness: 1, color: Colors.blueGrey),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('تسجيل الخروج'),
            onTap: () {
              authController.signOut();
              Navigator.of(context).pop();
            },
          ),
          //todo: show the version of the app and build number
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    final isMobile = isMobileDevice(context);
    if (isMobile) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildSearchField()),
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: () {
                  _showFiltersDialog(context);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      );
    } else {
      return Row(
        children: [
          Expanded(child: _buildSearchField()),
          const SizedBox(width: 10),
          Expanded(child: _buildFilters(context)),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              searchController.clear();
              productController.refreshProducts();
            },
          )
        ],
      );
    }
  }

  Widget _buildSearchField() {
    return GetBuilder<ProductController>(
      id: 'filters',
      builder: (productController) {
        return TextField(
          controller: searchController,
          decoration: InputDecoration(
            labelText: 'بحث',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                searchController.clear();
                productController.searchProducts('');
              },
            ),
          ),
          onChanged: productController.searchProducts,
        );
      },
    );
  }

  Widget _buildFilters(context) {
    return GetBuilder<ProductController>(
      id: 'filters',
      builder: (productController) {
        return Flex(
          direction: isMobileDevice(context) ? Axis.vertical : Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          // crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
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

  Widget _buildProductList(
    BuildContext context,
    ProductController productController,
  ) {
    final isMobile = isMobileDevice(context);
    final fontSize = isMobile ? 14.0 : 18.0;

    return Expanded(
      child: isMobile
          ? _buildMobileProductList()
          : _buildDesktopProductTable(context, fontSize),
    );
  }

  Widget _buildMobileProductList() {
    if (authController.storeType == StoreType.tiresAndRepairs) {
      return const TiresAndRepairsProductList();
    } else if (authController.storeType == StoreType.retailShop) {
      return const RetailShopProductList();
    }
    return const Center(child: Text('نوع المتجر غير معروف'));
  }

  Widget _buildDesktopProductTable(
    BuildContext context,
    double fontSize,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (authController.storeType == StoreType.tiresAndRepairs) {
      return TiresAndRepairsProductTable(
        fontSize: fontSize,
        screenWidth: screenWidth,
      );
    } else if (authController.storeType == StoreType.retailShop) {
      return RetailShopProductTable(
        fontSize: fontSize,
        screenWidth: screenWidth,
      );
    }
    return const Center(child: Text('نوع المتجر غير معروف'));
  }

  void _showProductInfoDialog(BuildContext context) {
    final totalAmount = productController.totalAmount;
    final productCount = productController.filteredProducts.length;
    final formattedTotalAmount = NumberFormat.currency(locale: 'ar', symbol: 'شيكل').format(totalAmount);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('معلومات المنتجات'),
          content: Text('المبلغ الإجمالي: $formattedTotalAmount\nعدد المنتجات: $productCount'),
          actions: <Widget>[
            TextButton(
              child: const Text('موافق'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showFiltersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('الفرز'),
          content: _buildFilters(context),
        );
      },
    );
  }
}
