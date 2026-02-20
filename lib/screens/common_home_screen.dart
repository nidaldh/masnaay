import 'package:flutter/material.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/app_navigation_drawer.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';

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
    return BaseScreen(
      title: storeName,
      paddingTop: true,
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
            _showProductInfoDialog(context);
          },
        ),
      ],
      drawer: const AppNavigationDrawer(),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () => router.push('/product-form'),
          heroTag: null,
          child: const Icon(Icons.add),
        ),
        SizedBox(height: Sizes.height_10),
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
            SizedBox(width: isMobile ? 0 : Sizes.width_10),
            if (!isMobile) Flexible(flex: 2, child: buildFilters(context)),
            if (isMobile) ...[
              Badge(
                isLabelVisible:
                    context.read<ProductProvider>().selectedFilters.isNotEmpty,
                child: IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () {
                    _showFiltersBottomSheet(context);
                  },
                ),
              ),
              BarcodeScannerIconButton(onBarcodeDetected: (barcode) {
                context.read<ProductProvider>().searchController.text = barcode;
                context.read<ProductProvider>().searchProducts(barcode);
              })
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return TextField(
          autofocus: false,
          controller: productProvider.searchController,
          onTapOutside: (controller) {
            FocusScope.of(context).unfocus();
          },
          decoration: InputDecoration(
            labelText: 'بحث',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                productProvider.searchController.clear();
                productProvider.searchProducts('');
              },
            ),
          ),
          onChanged: productProvider.searchProducts,
        );
      },
    );
  }

  void _showProductInfoDialog(BuildContext context) {
    final ProductProvider productProvider = context.read<ProductProvider>();
    final totalCost = productProvider.assumedTotalSale;
    final productCount = productProvider.filteredProducts.length;
    final formattedTotalCost = numberFormatter.format(totalCost);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('معلومات المنتج'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('عدد المنتجات: $productCount'),
              Text('المبلغ المجموع: $formattedTotalCost'),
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

  void _showFiltersBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Sizes.radius_20),
        ),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: Sizes.paddingAll_16,
            right: Sizes.paddingAll_16,
            top: Sizes.paddingAll_16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: Sizes.width_40,
                  height: Sizes.height_5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                ),
                SizedBox(height: Sizes.height_16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'تصفية المنتجات',
                      style: TextStyle(
                        fontSize: Sizes.textSize_18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Divider(thickness: Sizes.size_1),
                SizedBox(height: Sizes.height_16),
                buildFilters(context),
                SizedBox(height: Sizes.height_20),
                SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.redAccent, Colors.orange],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<ProductProvider>().clearSelectedFilters();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Sizes.radius_10),
                        ),
                        padding:
                            EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.filter_alt_off_rounded,
                              color: Colors.white),
                          SizedBox(width: Sizes.width_10),
                          Text(
                            'مسح الفلاتر',
                            style: TextStyle(
                              fontSize: Sizes.textSize_16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Sizes.height_16),
              ],
            ),
          ),
        );
      },
    );
  }
}
