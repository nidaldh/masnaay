import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/models/product/product_model.dart';

class ProductListSection extends StatefulWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final SalesProvider provider;

  const ProductListSection({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.provider,
  });

  @override
  State<ProductListSection> createState() => _ProductListSectionState();
}

class _ProductListSectionState extends State<ProductListSection> {
  late ProductProvider productProvider;
  List<ProductModel> allProducts = [];
  List<ProductModel> localFilteredProducts = [];
  bool isLocalLoading = true;
  String? searchQuery;

  @override
  void initState() {
    super.initState();
    productProvider = Provider.of<ProductProvider>(context, listen: false);
    widget.searchController.addListener(_onSearchChanged);
    
    // Initialize products
    if (productProvider.products.isEmpty && !productProvider.isLoading) {
      productProvider.fetchProducts(showLoading: false);
      // We'll update local products when provider updates
    } else {
      _updateLocalProducts();
    }
    
    // Initial search if there's text
    if (widget.searchController.text.isNotEmpty) {
      searchQuery = widget.searchController.text;
      _filterLocalProducts();
    }
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // This will be called when provider updates
    if (productProvider.products.isNotEmpty && 
        (allProducts.isEmpty || allProducts.length != productProvider.products.length)) {
      _updateLocalProducts();
    }
  }
  
  void _updateLocalProducts() {
    setState(() {
      allProducts = List<ProductModel>.from(productProvider.products);
      _filterLocalProducts();
      isLocalLoading = false;
    });
  }

  @override
  void dispose() {
    widget.searchController.removeListener(_onSearchChanged);
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      searchQuery = widget.searchController.text;
      _filterLocalProducts();
    });
  }
  
  void _filterLocalProducts() {
    if (searchQuery == null || searchQuery!.isEmpty) {
      localFilteredProducts = List<ProductModel>.from(allProducts);
    } else {
      // Split search query into words and filter out empty strings
      final searchWords = searchQuery!
          .toLowerCase()
          .split(' ')
          .where((word) => word.isNotEmpty)
          .toList();

      final nameFilteredProducts = allProducts.where((product) {
        final productName = product.name.toLowerCase();
        // Check if all search words exist in the product name
        return searchWords.every((word) => productName.contains(word));
      }).toList();

      final barcodeFilteredProducts = _filterProductsByBarcode(allProducts, searchQuery);

      // Combine results (distinct)
      localFilteredProducts = (nameFilteredProducts + barcodeFilteredProducts).toSet().toList();
    }
    
    // Sort the filtered products by ID descending
    try {
      localFilteredProducts.sort((a, b) {
        final aId = a.id;
        final bId = b.id;
        if (aId is num && bId is num) {
          return bId.compareTo(aId); // Sort by ID descending
        }
        return 0;
      });
    } catch (e) {
      print("Failed to sort products by ID: $e");
    }
  }
  
  List<ProductModel> _filterProductsByBarcode(List<ProductModel> products, String? searchQuery) {
    if (searchQuery == null || searchQuery.isEmpty) {
      return [];
    }

    return products.where((product) {
      if (product.barcodes != null && product.barcodes!.isNotEmpty) {
        return product.barcodes!.any((barcode) =>
            barcode.toLowerCase().contains(searchQuery.toLowerCase()));
      }
      return false;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<ProductProvider>(
      builder: (context, productProviderInstance, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingHorizontal_8,
                vertical: Sizes.paddingAll_12,
              ),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(Sizes.radius_8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      left: Sizes.paddingHorizontal_8,
                      bottom: Sizes.paddingAll_12,
                    ),
                    child: Text(
                      'products'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      _buildBarcodeButton(context, productProviderInstance),
                      SizedBox(width: Sizes.width_8),
                      Expanded(
                        child: _buildSearchField(context, theme),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: Sizes.height_12),
            Expanded(
              child: _buildProductList(context, productProviderInstance),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBarcodeButton(BuildContext context, ProductProvider provider) {
    return Material(
      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_4),
        child: BarcodeScannerIconButton(
          onBarcodeDetected: (barcode) =>
              _handleBarcodeDetection(barcode, provider, context),
        ),
      ),
    );
  }

  Widget _buildSearchField(BuildContext context, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.3),
        ),
      ),
      child: TextField(
        controller: widget.searchController,
        decoration: InputDecoration(
          hintText: 'searchByNameOrBarcodeHint'.tr(),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_14,
            horizontal: Sizes.paddingHorizontal_8,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          suffixIcon: widget.searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () {
                    widget.searchController.clear();
                  },
                )
              : null,
        ),
        onChanged: (value) {
          setState(() {});
        },
      ),
    );
  }

  void _handleBarcodeDetection(
      String barcode, ProductProvider provider, BuildContext context) {
    try {
      // Try to find the product in our local list first
      ProductModel? product;
      
      try {
        product = allProducts.firstWhere(
          (p) => p.barcodes != null && p.barcodes!.contains(barcode),
        );
      } catch (e) {
        // If not found in local list, try the provider's method
        product = provider.getProductByBarcode(barcode);
      }
      
      if (product != null) {
        widget.provider.addProduct(product);
        widget.searchController.clear();
        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      print("Barcode detection error: ${e.toString()}");
    }
  }

  Widget _buildProductList(BuildContext context, ProductProvider productProviderInstance) {
    // If our local data is still loading, show a loading indicator
    if (isLocalLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: Sizes.height_16),
            Text('loadingProducts'.tr(),
                style: Theme.of(context).textTheme.titleSmall),
          ],
        ),
      );
    }

    // If provider has changed, update our local data
    if (productProviderInstance.products.isNotEmpty && 
        allProducts.length != productProviderInstance.products.length) {
      Future.microtask(() => _updateLocalProducts());
    }

    if (localFilteredProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off,
                size: Sizes.iconSize_60,
                color: Theme.of(context).disabledColor),
            SizedBox(height: Sizes.height_16),
            Text(
              'noProductsMatchSearch'.tr(),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Use the localFilteredProducts directly - they're already sorted in _filterLocalProducts
    return ListView.builder(
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingHorizontal_8, vertical: Sizes.vertical_8),
      itemCount: localFilteredProducts.length,
      itemBuilder: (context, index) {
        final product = localFilteredProducts[index];
        String attributesString = widget.invoiceAttributes.map((attribute) {
          final value = product.attributes[attribute.key];
          return value != null ? " / $value" : '';
        }).join('');

        // Rest of the build logic remains the same
        return Card(
          elevation: Sizes.elevation_2,
          margin: EdgeInsets.symmetric(
              vertical: Sizes.paddingAll_4, horizontal: Sizes.paddingAll_4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_8)),
          child: InkWell(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
            onTap: () {
              widget.provider.addProduct(product);
            },
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: Sizes.height_4),
                        Row(
                          children: [
                            _buildInfoChip(
                              context,
                              'price'.tr(),
                              numberFormatter.format(product.salePrice),
                              Icons.attach_money,
                            ),
                            SizedBox(width: Sizes.width_8),
                            _buildInfoChip(
                              context,
                              'quantity'.tr(),
                              product.quantity.toString(),
                              Icons.inventory_2,
                            ),
                          ],
                        ),
                        if (attributesString.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: Sizes.paddingAll_8),
                            child: Text(
                              attributesString.substring(3),
                              // Remove first " / "
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    padding: EdgeInsets.all(Sizes.paddingAll_8),
                    child: Icon(
                      Icons.add_shopping_cart,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoChip(
      BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_8,
        vertical: Sizes.paddingAll_4,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(Sizes.radius_4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: Sizes.iconSize_14,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          SizedBox(width: Sizes.width_4),
          Text(
            '$label: $value',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
