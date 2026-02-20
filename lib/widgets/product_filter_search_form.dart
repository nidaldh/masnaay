import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:easy_localization/easy_localization.dart';

enum FilterType {
  dropdown,
  text,
  boolean,
  date,
}

class ProductFilterSearchForm extends StatelessWidget {
  final List<ProductAttribute> filterableAttributes =
      UserManager.store?.filterableAttributes ?? [];

  ProductFilterSearchForm({super.key});

  void _showProductInfoDialog(BuildContext context) {
    final ProductProvider productProvider = context.read<ProductProvider>();
    final totalCost = productProvider.productTotalAmount;
    final productCount = productProvider.filteredProducts.length;
    final formattedTotalCost = numberFormatter.format(totalCost);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: Text('productInfo'.tr(), style: theme.textTheme.titleLarge),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${'productCount'.tr()}: $productCount',
                  style: theme.textTheme.bodyMedium),
              Text('${'total'.tr()}: $formattedTotalCost',
                  style: theme.textTheme.bodyMedium),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text('close'.tr(), style: theme.textTheme.labelLarge),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      desktopBuilder: (context) => Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildSearchField(context),
              ),
              IconButton(
                icon: const Icon(Icons.info_outline_rounded),
                onPressed: () => _showProductInfoDialog(context),
              ),
            ],
          ),
          _buildFilters(context),
        ],
      ),
      mobileBuilder: (context) => Row(
        children: [
          Expanded(
            child: _buildSearchField(context),
          ),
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
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => _showProductInfoDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        final theme = Theme.of(context);
        return Row(
          children: [
            Expanded(
              child: TextField(
                autofocus: false,
                controller: productProvider.searchController,
                onTapOutside: (controller) {
                  FocusScope.of(context).unfocus();
                },
                decoration: InputDecoration(
                  labelText: 'search'.tr(),
                  labelStyle: theme.textTheme.bodyMedium,
                  prefixIcon: Icon(Icons.search, size: Sizes.iconSize_20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: IconButton(
                    icon: Icon(Icons.clear, size: Sizes.iconSize_20),
                    onPressed: () {
                      productProvider.searchController.clear();
                      productProvider.searchProducts('');
                    },
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: Sizes.horizontal_16,
                    vertical: Sizes.vertical_10,
                  ),
                ),
                style: theme.textTheme.bodyMedium,
                onChanged: productProvider.searchProducts,
              ),
            ),
            BarcodeScannerIconButton(
              onBarcodeDetected: (barcode) {
                context.read<ProductProvider>().searchController.text = barcode;
                context.read<ProductProvider>().searchProducts(barcode);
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
        final theme = Theme.of(context);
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
              spacing: Sizes.vertical_15,
              children: [
                Container(
                  width: Sizes.width_40,
                  height: Sizes.height_5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'filterProducts'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: Sizes.iconSize_20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Divider(thickness: Sizes.size_1),
                _buildFilters(context),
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
                              color: Colors.white, size: Sizes.iconSize_20),
                          SizedBox(width: Sizes.width_10),
                          Text(
                            'clearFilters'.tr(),
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilters(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFilterGroups(
                  context, productProvider, filterableAttributes),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterGroups(
    BuildContext context,
    ProductProvider productProvider,
    List<ProductAttribute> filterableAttributes,
  ) {
    final theme = Theme.of(context);
    final basicFilters = _buildBasicFilters(context, productProvider);

    final categorizedFilters = _categorizeFilers(filterableAttributes, context);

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
      spacing: Sizes.vertical_10,
      children: [
        Text(title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            )),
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
        title: 'showZeroQuantity'.tr(),
        value: productProvider.showZeroQuantity,
        onChanged: (value) {
          productProvider.showZeroQuantity = value;
          productProvider.filterProducts();
        },
        theme: theme,
        context: context,
      ),
      _buildFilterCard(
        title: 'showZeroCost'.tr(),
        value: productProvider.showZeroCost,
        onChanged: (value) {
          productProvider.showZeroCost = value;
          productProvider.filterProducts();
        },
        theme: theme,
        context: context,
      ),
    ];
  }

  Widget _buildFilterCard({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required ThemeData theme,
    required BuildContext context,
  }) {
    return Card(
      elevation: Sizes.elevation_1,
      child: SwitchListTile(
        title: Text(title, style: theme.textTheme.bodyMedium),
        value: value,
        onChanged: onChanged,
        contentPadding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
        activeThumbColor: theme.colorScheme.primary,
        inactiveThumbColor: Theme.of(context).primaryColor,
        inactiveTrackColor: Colors.grey[300],
      ),
    );
  }

  Map<FilterType, List<Widget>> _categorizeFilers(
      List<ProductAttribute> attributes, BuildContext context) {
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
        return 'categories'.tr();
      case FilterType.text:
        return 'textProperties'.tr();
      case FilterType.boolean:
        return 'options'.tr();
      case FilterType.date:
        return 'dates'.tr();
    }
  }

  Widget? _buildFilterWidget(
    BuildContext context,
    ProductProvider productProvider,
    ProductAttribute attribute,
    bool isMobile,
  ) {
    final fieldWidth = isMobile ? double.infinity : Sizes.width_255;
    final theme = Theme.of(context);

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
            style: theme.textTheme.bodyMedium,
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
            initialValue: productProvider.selectedFilters[attribute.key],
            isExpanded: true,
            decoration: InputDecoration(
              labelText: attribute.name,
              labelStyle: theme.textTheme.bodyMedium,
              prefixIcon: Icon(Icons.filter_list, size: Sizes.iconSize_20),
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
              DropdownMenuItem<String>(
                value: null,
                child: Text('all'.tr(), style: theme.textTheme.bodyMedium),
              ),
              ...options.map(
                (option) => DropdownMenuItem<String>(
                  value: option,
                  child: Text(option, style: theme.textTheme.bodyMedium),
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
              title: Text(attribute.name, style: theme.textTheme.bodyMedium),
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
            style: theme.textTheme.bodyMedium,
          ),
        );
    }
  }
}
