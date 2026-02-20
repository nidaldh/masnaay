import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/models/product/product_model.dart';

class ProductListSection extends StatefulWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final SalesProvider provider;

  final bool isGridView;
  final int gridCrossAxisCount;

  const ProductListSection({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.provider,
    this.isGridView = true,
    this.gridCrossAxisCount = 6,
  });

  @override
  State<ProductListSection> createState() => _ProductListSectionState();
}

class _ProductListSectionState extends State<ProductListSection> {
  // ... (previous state variables remain same)
  late ProductProvider productProvider;
  List<ProductModel> allProducts = [];
  List<ProductModel> localFilteredProducts = [];
  bool isLocalLoading = true;
  String? searchQuery;
  String? _selectedGroup = 'all';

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

  // ... (rest of methods remain same until build or _buildProductList)
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (productProvider.products.isNotEmpty &&
        (allProducts.isEmpty ||
            allProducts.length != productProvider.products.length)) {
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
    // Start with all products
    localFilteredProducts = List<ProductModel>.from(allProducts);

    // Apply group filter
    if (_selectedGroup != null && _selectedGroup != 'all') {
      if (_selectedGroup == 'no_group') {
        localFilteredProducts = localFilteredProducts
            .where((p) => p.group == null || (p.group?.isEmpty ?? true))
            .toList();
      } else {
        localFilteredProducts = localFilteredProducts
            .where((p) => p.group == _selectedGroup)
            .toList();
      }
    }

    // Apply search filter (name + barcode)
    if (!(searchQuery == null || searchQuery!.isEmpty)) {
      // Split search query into words and filter out empty strings
      final searchWords = searchQuery!
          .toLowerCase()
          .split(' ')
          .where((word) => word.isNotEmpty)
          .toList();

      final nameFilteredProducts = localFilteredProducts.where((product) {
        final productName = product.name.toLowerCase();
        // Check if all search words exist in the product name
        return searchWords.every((word) => productName.contains(word));
      }).toList();

      final barcodeFilteredProducts =
          _filterProductsByBarcode(localFilteredProducts, searchQuery);

      // Combine results (distinct)
      localFilteredProducts =
          (nameFilteredProducts + barcodeFilteredProducts).toSet().toList();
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

  List<ProductModel> _filterProductsByBarcode(
      List<ProductModel> products, String? searchQuery) {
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
                    color: Colors.black.withAlpha(5),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (productProviderInstance.groups.isNotEmpty) ...[
                    _buildGroupFilter(context, theme, productProviderInstance),
                    SizedBox(height: Sizes.height_8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: _buildSearchField(context, theme),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildProductList(context, productProviderInstance),
            ),
          ],
        );
      },
    );
  }

  // Restored methods
  Widget _buildGroupFilter(
      BuildContext context, ThemeData theme, ProductProvider provider) {
    final List<String> groupList = provider.groups.toList()..sort();
    final chips = <Widget>[
      ChoiceChip(
        label: Text('all'.tr()),
        selected: _selectedGroup == 'all',
        onSelected: (selected) {
          setState(() {
            _selectedGroup = 'all';
            _filterLocalProducts();
          });
        },
      ),
      ...groupList.map((g) => ChoiceChip(
            label: Text(g),
            selected: _selectedGroup == g,
            onSelected: (selected) {
              setState(() {
                _selectedGroup = g;
                _filterLocalProducts();
              });
            },
          )),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'group'.tr(),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        SizedBox(height: Sizes.height_8),
        if (chips.isEmpty)
          Text(
            'noGroups'.tr(),
            style: Theme.of(context).textTheme.bodySmall,
          )
        else
          Wrap(
            spacing: Sizes.width_8,
            runSpacing: Sizes.height_8,
            children: chips,
          ),
      ],
    );
  }

  Widget _buildSearchField(BuildContext context, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(
          color: theme.colorScheme.outline.withAlpha(30),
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

  // Re-implementing _buildProductList to support Grid/List

  Widget _buildProductList(
      BuildContext context, ProductProvider productProviderInstance) {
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

    // Grid View
    if (widget.isGridView) {
      return GridView.builder(
        padding: EdgeInsets.all(Sizes.paddingAll_8),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: widget.gridCrossAxisCount,
          childAspectRatio: 0.8, // Adjust aspect ratio for card height
          crossAxisSpacing: Sizes.width_8,
          mainAxisSpacing: Sizes.height_8,
        ),
        itemCount: localFilteredProducts.length,
        itemBuilder: (context, index) {
          return _buildProductCard(context, localFilteredProducts[index],
              isGrid: true);
        },
      );
    }

    // List View
    return ListView.builder(
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingHorizontal_8, vertical: Sizes.vertical_8),
      itemCount: localFilteredProducts.length,
      itemBuilder: (context, index) {
        return _buildProductCard(context, localFilteredProducts[index],
            isGrid: false);
      },
    );
  }

  Widget _buildProductCard(BuildContext context, ProductModel product,
      {required bool isGrid}) {
    String attributesString = widget.invoiceAttributes.map((attribute) {
      final value = product.attributes[attribute.key];
      return value != null ? " / $value" : '';
    }).join('');

    final cardContent = InkWell(
      borderRadius: BorderRadius.circular(Sizes.radius_8),
      onTap: () {
        widget.provider.addProduct(product);
      },
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: isGrid
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: Sizes.height_8),
                        // Attribute chips or text
                        if (attributesString.isNotEmpty)
                          Text(
                            attributesString.substring(3),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                          ),
                        const Spacer(),
                        // Price and Qty
                        Wrap(
                          spacing: Sizes.width_4,
                          runSpacing: Sizes.height_4,
                          children: [
                            _buildInfoChip(
                              context,
                              'price'.tr(),
                              numberFormatter.format(product.salePrice),
                              Icons.attach_money,
                            ),
                            _buildInfoChip(
                              context,
                              'quantity'.tr(),
                              product.quantity.toString(),
                              Icons.inventory_2,
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              )
            : Row(
                // Original List Row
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
                      color:
                          Theme.of(context).colorScheme.primary.withAlpha(10),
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
    );

    return Card(
      elevation: Sizes.elevation_2,
      margin: EdgeInsets.all(Sizes.paddingAll_4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: cardContent,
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
        color:
            Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(50),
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
          Flexible(
            child: Text(
              '$label: $value',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
