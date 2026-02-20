import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/screens/base_screen.dart';
import 'package:stocktaking/screens/customer/customer_screen.dart';
import 'package:stocktaking/screens/product_form_screen.dart';
import 'package:stocktaking/screens/sales_screen.dart';
import 'package:stocktaking/screens/sales_report_screen.dart';
import 'package:stocktaking/screens/warehouse_screen.dart';

class CommonHomeScreen extends StatelessWidget {
  final String storeName;
  final String userEmail;
  final Widget productList;
  final Widget Function(BuildContext) buildFilters;
  final bool isMobile;

  const CommonHomeScreen({
    super.key,
    required this.storeName,
    required this.userEmail,
    required this.productList,
    required this.buildFilters,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final productController = Get.put(ProductController());
    final authController = Get.find<AuthController>();

    return BaseScreen(
      title: storeName,
      body: Column(
        children: [
          _buildSearchAndFilters(context),
          const SizedBox(height: 20),
          Expanded(child: productList),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline_rounded),
          onPressed: () {
            productController.exportProductsToExcel();
            _showProductInfoDialog(context, productController);
          },
        ),
      ],
      drawer: _buildDrawer(context, authController),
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

  Widget _buildDrawer(BuildContext context, AuthController authController) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.blueGrey),
            child: Column(
              children: [
                Text(storeName,
                    style: const TextStyle(color: Colors.white, fontSize: 24)),
                const SizedBox(height: 10),
                Text(userEmail,
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.assessment),
            title: const Text('تقرير المبيعات'),
            onTap: () {
              Get.to(() => const SalesReportScreen());
            },
          ),
          const Divider(thickness: 1, color: Colors.blueGrey),
          ListTile(
            leading: const Icon(Icons.warehouse),
            title: const Text('المخزن'),
            onTap: () {
              Get.to(() => const WarehouseScreen());
            },
          ),
          const Divider(thickness: 1, color: Colors.blueGrey),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('الزبائن'),
            onTap: () {
              Get.to(() => CustomerScreen());
            },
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
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    return Column(
      children: [
        Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Flexible(flex: 1, child: _buildSearchField()),
            SizedBox(width: isMobile ? 0 : 10),
            if (!isMobile) Flexible(flex: 2, child: buildFilters(context)),
            if (isMobile)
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
  }

  Widget _buildSearchField() {
    final searchController = TextEditingController();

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

  void _showProductInfoDialog(
      BuildContext context, ProductController productController) {
    final totalCost = productController.totalCost;
    final productCount = productController.filteredProducts.length;
    final formattedTotalCost =
        NumberFormat.currency(locale: 'ar', symbol: 'شيكل').format(totalCost);
    final formattedAssumedTotalSales =
        NumberFormat.currency(locale: 'ar', symbol: 'شيكل')
            .format(productController.assumedTotalSale);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('معلومات المنتج'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('عدد المنتجات: $productCount'),
              Text('المبلغ الإجمالي: $formattedTotalCost'),
              Text('المبلغ الموتوقع من البيع : $formattedAssumedTotalSales'),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('إغلاق'),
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
          title: const Text('تصفية المنتجات'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildFilters(context),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('إغلاق'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
