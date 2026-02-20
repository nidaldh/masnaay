import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/retail_shop/mobile_product_screen.dart';
import 'package:mahaly/screens/retail_shop/desktop_product_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/app_navigation_drawer.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/number_formatter.dart';

class ProductHomeScreen extends StatefulWidget {
  const ProductHomeScreen({super.key});

  @override
  State<ProductHomeScreen> createState() => _ProductHomeScreenState();
}

class _ProductHomeScreenState extends State<ProductHomeScreen> {
  List<ProductAttribute> _filterableAttributes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    setState(() => _isLoading = true);
    await _loadAttributes();
    setState(() => _isLoading = false);
  }

  Future<void> _loadAttributes() async {
    _filterableAttributes = UserManager.store?.filterableAttributes ?? [];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final storeName = UserManager.store?.storeName ?? '';

    return BaseScreen(
      title: storeName,
      paddingTop: true,
      body: Column(
        children: [
          _buildSearchAndFilters(context),
          Expanded(
            child: ResponsiveUtils.isLargeScreen(context)
                ? DesktopProductScreen(buildFilters: buildFilters)
                : MobileProductScreen(buildFilters: buildFilters),
          ),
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
            SizedBox(
                width: !ResponsiveUtils.isLargeScreen(context)
                    ? 0
                    : Sizes.width_10),
            if (!ResponsiveUtils.isLargeScreen(context))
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
            BarcodeScannerIconButton(
              onBarcodeDetected: (barcode) {
                context.read<ProductProvider>().searchController.text = barcode;
                context.read<ProductProvider>().searchProducts(barcode);
              },
            ),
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
    final totalCost = productProvider.productTotalAmount;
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
              Text(' المجموع: $formattedTotalCost'),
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

  // Existing filter-related methods remain unchanged
  Widget buildFilters(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        return _buildDesktopFilters(context, productProvider);
      },
    );
  }

  Widget _buildDesktopFilters(
      BuildContext context, ProductProvider productProvider) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterGroups(context, productProvider, _filterableAttributes),
        ],
      ),
    );
  }

  Widget _buildFilterGroups(
    BuildContext context,
    ProductProvider productProvider,
    List<ProductAttribute> filterableAttributes,
  ) {
    final theme = Theme.of(context);
    final basicFilters = _buildBasicFilters(context, productProvider);

    final categorizedFilters = _categorizeFilers(filterableAttributes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: Sizes.horizontal_16,
          runSpacing: Sizes.vertical_15,
          children: basicFilters,
        ),
        ...categorizedFilters.entries.map((entry) {
          if (entry.value.isEmpty) return const SizedBox.shrink();
          return _buildFilterSection(
            title: _getFilterSectionTitle(entry.key),
            filters: entry.value,
            theme: theme,
          );
        }),
      ],
    );
  }

  Widget _buildFilterSection({
    required String title,
    required List<Widget> filters,
    required ThemeData theme,
  }) {
    if (filters.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: Sizes.height_20),
        Text(title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            )),
        SizedBox(height: Sizes.height_10),
        Wrap(
          spacing: Sizes.horizontal_16,
          runSpacing: Sizes.vertical_15,
          children: filters,
        ),
      ],
    );
  }

  List<Widget> _buildBasicFilters(
      BuildContext context, ProductProvider productProvider) {
    final theme = Theme.of(context);

    return [
      _buildFilterCard(
        title: 'إظهار المنتجات التي نفذت كميتها',
        value: productProvider.showZeroQuantity,
        onChanged: (value) {
          productProvider.showZeroQuantity = value;
          productProvider.filterProducts();
        },
        theme: theme,
      ),
      _buildFilterCard(
        title: 'إظهار المنتجات التي تحتاج سعر التكلفة',
        value: productProvider.showZeroCost,
        onChanged: (value) {
          productProvider.showZeroCost = value;
          productProvider.filterProducts();
        },
        theme: theme,
      ),
    ];
  }

  Widget _buildFilterCard({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required ThemeData theme,
  }) {
    return Card(
      elevation: Sizes.elevation_1,
      child: SwitchListTile(
        title: Text(title),
        value: value,
        onChanged: onChanged,
        contentPadding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
        activeColor: theme.colorScheme.primary,
        inactiveThumbColor: Theme.of(context).primaryColor,
        inactiveTrackColor: Colors.grey[300],
      ),
    );
  }

  Map<FilterType, List<Widget>> _categorizeFilers(
      List<ProductAttribute> attributes) {
    final Map<FilterType, List<Widget>> categorizedFilters = {
      FilterType.dropdown: [],
      FilterType.text: [],
      FilterType.boolean: [],
      FilterType.date: [],
    };

    for (var attribute in attributes) {
      final widget = _buildFilterWidget(
          context, context.read<ProductProvider>(), attribute, false);
      if (widget != null) {
        switch (attribute.type) {
          case FieldType.dropdown:
            categorizedFilters[FilterType.dropdown]!.add(widget);
            break;
          case FieldType.text:
          case FieldType.double:
          case FieldType.integer:
            categorizedFilters[FilterType.text]!.add(widget);
            break;
          case FieldType.boolean:
            categorizedFilters[FilterType.boolean]!.add(widget);
            break;
          case FieldType.date:
            categorizedFilters[FilterType.date]!.add(widget);
            break;
        }
      }
    }
    return categorizedFilters;
  }

  String _getFilterSectionTitle(FilterType type) {
    switch (type) {
      case FilterType.dropdown:
        return 'تصنيفات';
      case FilterType.text:
        return 'خصائص نصية';
      case FilterType.boolean:
        return 'خيارات';
      case FilterType.date:
        return 'تواريخ';
    }
  }

  Widget? _buildFilterWidget(
    BuildContext context,
    ProductProvider productProvider,
    ProductAttribute attribute,
    bool isMobile,
  ) {
    final fieldWidth = isMobile ? double.infinity : Sizes.width_255;

    switch (attribute.type) {
      case FieldType.text:
      case FieldType.double:
      case FieldType.integer:
        return SizedBox(
          width: fieldWidth,
          child: CustomizedInputField(
            key: ValueKey('filter_${attribute.key}'),
            initialValue: productProvider.selectedFilters[attribute.key],
            labelText: attribute.name,
            onChanged: (value) {
              if (value.isEmpty) {
                productProvider.selectedFilters.remove(attribute.key);
              } else {
                productProvider.selectedFilters[attribute.key] = value;
              }
              productProvider.filterProducts();
            },
          ),
        );

      case FieldType.dropdown:
        final options = OptionsService().getOptionsForAttribute(
          attribute.key,
          includeEmpty: true,
        );
        if (options.isEmpty) return null;

        return SizedBox(
          width: fieldWidth,
          child: DropdownButtonFormField<String>(
            key: ValueKey('filter_${attribute.key}'),
            value: productProvider.selectedFilters[attribute.key],
            isExpanded: true,
            decoration: InputDecoration(
              labelText: attribute.name,
              prefixIcon: const Icon(Icons.filter_list),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: Sizes.horizontal_16,
                vertical: Sizes.vertical_15,
              ),
            ),
            onChanged: (newValue) {
              if (newValue == null) {
                productProvider.selectedFilters.remove(attribute.key);
              } else {
                productProvider.selectedFilters[attribute.key] = newValue;
              }
              productProvider.filterProducts();
            },
            items: [
              const DropdownMenuItem<String>(
                value: null,
                child: Text('الكل'),
              ),
              ...options.map(
                (option) => DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                ),
              ),
            ],
          ),
        );

      case FieldType.boolean:
        return SizedBox(
          width: fieldWidth,
          child: Card(
            key: ValueKey('filter_${attribute.key}'),
            child: SwitchListTile(
              title: Text(attribute.name),
              value: productProvider.selectedFilters[attribute.key] ?? false,
              onChanged: (newValue) {
                if (newValue) {
                  productProvider.selectedFilters[attribute.key] = true;
                } else {
                  productProvider.selectedFilters.remove(attribute.key);
                }
                productProvider.filterProducts();
              },
              contentPadding:
                  EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
            ),
          ),
        );

      case FieldType.date:
        return SizedBox(
          width: fieldWidth,
          child: CustomizedInputField(
            key: ValueKey('filter_${attribute.key}'),
            initialValue: productProvider.selectedFilters[attribute.key] != null
                ? dateFormatter
                    .format(productProvider.selectedFilters[attribute.key])
                : null,
            labelText: attribute.name,
            readOnly: true,
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) {
                productProvider.selectedFilters[attribute.key] = date;
                productProvider.filterProducts();
              }
            },
          ),
        );
    }
  }
}

enum FilterType {
  dropdown,
  text,
  boolean,
  date,
}
