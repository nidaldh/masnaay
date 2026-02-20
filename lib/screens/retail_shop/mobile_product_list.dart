import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';
import 'package:mahaly/providers/sales_provider.dart';

class MobileProductList extends StatefulWidget {
  const MobileProductList({super.key});

  @override
  State<MobileProductList> createState() => _MobileProductListState();
}

class _MobileProductListState extends State<MobileProductList> {
  int _currentPage = 1; // Added pagination state
  int _rowsPerPage = 25; // Added rows per page state

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        if (productProvider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: Sizes.size_50,
                  height: Sizes.size_50,
                  child: const CircularProgressIndicator(),
                ),
                SizedBox(height: Sizes.height_16),
                Text('loadingProducts'.tr()),
              ],
            ),
          );
        }

        if (productProvider.filteredProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined,
                    size: Sizes.iconSize_64, color: Colors.grey),
                SizedBox(height: Sizes.height_16),
                Text(
                  'noProductsMatchSearch'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: Colors.grey[700]),
                ),
              ],
            ),
          );
        }

        final paginatedProducts =
            _getPaginatedProducts(productProvider.filteredProducts);

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: paginatedProducts.length,
                itemBuilder: (context, index) {
                  final product = paginatedProducts[index];

                  return Card(
                    margin: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingAll_4,
                        vertical: Sizes.paddingAll_2),
                    elevation: Sizes.elevation_1,
                    child: InkWell(
                      onTap: () =>
                          navigateTo('/product-form', extra: product.id),
                      onDoubleTap: () => _showAddToCartSheet(context, product),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: Sizes.paddingAll_8,
                            vertical: Sizes.paddingAll_8),
                        child: Row(
                          children: [
                            Container(
                              width: Sizes.size_50,
                              height: Sizes.size_50,
                              decoration: BoxDecoration(
                                color: product.quantity <= 0
                                    ? Colors.red[100]
                                    : Colors.grey[200],
                                borderRadius:
                                    BorderRadius.circular(Sizes.radius_8),
                              ),
                              child: Center(
                                child: Text(
                                  '${product.quantity}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: product.quantity <= 0
                                            ? Colors.red
                                            : Colors.grey[600],
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            ),
                            SizedBox(width: Sizes.width_8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  SizedBox(height: Sizes.height_4),
                                  Wrap(
                                    spacing: Sizes.horizontal_8,
                                    runSpacing: Sizes.vertical_5,
                                    children: [
                                      ...(UserManager.store?.mobileAttributes ??
                                              [])
                                          .where((attr) =>
                                              product.attributes[attr.key] !=
                                              null)
                                          .map(
                                            (attr) => Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: Sizes.paddingAll_8,
                                                vertical: Sizes.paddingAll_4,
                                              ),
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: Colors.grey[300]!,
                                                  width: Sizes.size_1,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        Sizes.radius_8),
                                              ),
                                              child: RichText(
                                                text: TextSpan(
                                                  text: '${attr.name}: ',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: Colors.grey[600],
                                                      ),
                                                  children: [
                                                    TextSpan(
                                                      text:
                                                          '${product.attributes[attr.key]}',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Theme.of(
                                                                    context)
                                                                .primaryColor,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              numberFormatter.format(product.salePrice),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (productProvider.filteredProducts.length > _rowsPerPage)
              _buildPaginationControls(productProvider.filteredProducts.length),
          ],
        );
      },
    );
  }

  List<dynamic> _getPaginatedProducts(List<dynamic> products) {
    final int startIndex = (_currentPage - 1) * _rowsPerPage;
    final int endIndex = startIndex + _rowsPerPage > products.length
        ? products.length
        : startIndex + _rowsPerPage;
    return products.sublist(startIndex, endIndex);
  }

  Widget _buildPaginationControls(int totalProducts) {
    final int totalPages = (totalProducts / _rowsPerPage).ceil();

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: PaginationControls(
        currentPage: _currentPage - 1,
        // Convert to 0-based index
        totalPages: totalPages,
        onPageChanged: (page) {
          // Add haptic feedback for mobile
          HapticFeedback.lightImpact();
          setState(() {
            _currentPage = page + 1; // Convert back to 1-based index
          });
        },
        rowsPerPage: _rowsPerPage,
        onRowsPerPageChanged: (newValue) {
          setState(() {
            _rowsPerPage = newValue;
            _currentPage = 1; // Reset to first page
          });
        },
        totalItems: totalProducts,
        currentItemsCount: _getPaginatedProducts(
          context.read<ProductProvider>().filteredProducts,
        ).length,
      ),
    );
  }

  Future<void> _showAddToCartSheet(
      BuildContext context, dynamic product) async {
    final outerContext = context;
    final TextEditingController quantityController =
        TextEditingController(text: '1');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Sizes.radius_16)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: Theme.of(sheetContext)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      numberFormatter.format(product.salePrice),
                      style: Theme.of(sheetContext).textTheme.titleSmall,
                    ),
                  ],
                ),
                SizedBox(height: Sizes.height_12),
                Text(
                  'quantity'.tr(),
                  style: Theme.of(sheetContext)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: Sizes.height_8),
                TextField(
                  controller: quantityController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: false),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                  ),
                ),
                SizedBox(height: Sizes.height_16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: Text('cancel'.tr()),
                    ),
                    SizedBox(width: Sizes.width_8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () {
                        final qty = int.tryParse(quantityController.text) ?? 0;
                        if (qty <= 0) {
                          return;
                        }
                        final salesProvider =
                            outerContext.read<SalesProvider>();
                        final currentQty =
                            salesProvider.selectedProducts[product] ?? 0;
                        if (currentQty == 0) {
                          salesProvider.addProduct(product);
                          salesProvider.setProductQuantity(product, qty);
                        } else {
                          salesProvider.setProductQuantity(
                              product, currentQty + qty);
                        }
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(outerContext).showSnackBar(
                          SnackBar(content: Text('productAddedToCart'.tr())),
                        );
                      },
                      label: Text('add'.tr()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
