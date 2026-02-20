import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/app_navigation_drawer.dart';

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

    return BaseScreen(
      title: storeName,
      body: Column(
        children: [
          _buildSearchAndFilters(context),
          Expanded(child: productList),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline_rounded),
          onPressed: () {
            _showProductInfoDialog(context, productController);
          },
        ),
      ],
      drawer: const AppNavigationDrawer(),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () => router.push('/product/add'),
          heroTag: null,
          child: const Icon(Icons.add),
        ),
        const SizedBox(height: 10),
        FloatingActionButton(
          onPressed: () => router.push('/sales'),
          backgroundColor: Colors.orange,
          heroTag: null,
          child: const Icon(Icons.shopping_cart),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    return Column(
      children: [
        Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Flexible(flex: 1, child: _buildSearchField(context)),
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
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return GetBuilder<ProductController>(
      id: 'filters',
      builder: (productController) {
        return TextField(
          autofocus: false,
          controller: productController.searchController,
          onTapOutside: (controller) {
            FocusScope.of(context).unfocus();
          },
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
                productController.searchController.clear();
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
        NumberFormat.currency(locale: 'ar', symbol: '₪').format(totalCost);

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
