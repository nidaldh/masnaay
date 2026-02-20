import 'package:flutter/material.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/protected_widget.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:easy_localization/easy_localization.dart';

class DesktopProductTable extends StatefulWidget {
  const DesktopProductTable({super.key});

  @override
  State<DesktopProductTable> createState() => _DesktopProductTableState();
}

class _DesktopProductTableState extends State<DesktopProductTable> {
  int _currentPage = 0;
  int _rowsPerPage = 10;
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();

  List<ProductAttribute>? get filterableAttributes =>
      UserManager.store?.tableAttributes;

  bool get enableReservation => UserManager.store?.enableReservation ?? false;

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        if (productProvider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                SizedBox(height: Sizes.height_16),
                Text(
                  'loadingProducts'.tr(),
                  style: theme.textTheme.bodyMedium,
                ),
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
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.grey[700]),
                ),
              ],
            ),
          );
        }

        // Calculate pagination values
        final int totalItems = productProvider.filteredProducts.length;
        final int totalPages = (totalItems / _rowsPerPage).ceil();
        final int startIndex = _currentPage * _rowsPerPage;
        final int endIndex = (startIndex + _rowsPerPage > totalItems)
            ? totalItems
            : startIndex + _rowsPerPage;

        // Get current page items
        final currentPageItems =
            productProvider.filteredProducts.sublist(startIndex, endIndex);

        return Card(
          elevation: Sizes.elevation_2,
          margin: EdgeInsets.all(Sizes.paddingAll_8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTableHeader(context, productProvider, filterableAttributes),
              Expanded(
                child: _buildTableBody(
                  context,
                  productProvider,
                  filterableAttributes,
                  currentPageItems,
                ),
              ),
              _buildTableFooter(context, productProvider),
              _buildPaginationControls(totalPages),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaginationControls(int totalPages) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_8,
        horizontal: Sizes.paddingAll_16,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                '${'productCount'.tr()}: ',
                style: theme.textTheme.bodyMedium,
              ),
              DropdownButton<int>(
                value: _rowsPerPage,
                items: [10, 25, 50, 100].map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('$value', style: theme.textTheme.bodyMedium),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    setState(() {
                      _rowsPerPage = newValue;
                      _currentPage = 0; // Reset to first page
                    });
                  }
                },
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.first_page),
                onPressed: _currentPage > 0
                    ? () => setState(() => _currentPage = 0)
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: _currentPage > 0
                    ? () => setState(() => _currentPage--)
                    : null,
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
                child: Text(
                  'pageOf'.tr(namedArgs: {
                    'current': (_currentPage + 1).toString(),
                    'total': totalPages.toString()
                  }),
                  style: theme.textTheme.bodySmall,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: _currentPage < totalPages - 1
                    ? () => setState(() => _currentPage++)
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.last_page),
                onPressed: _currentPage < totalPages - 1
                    ? () => setState(() => _currentPage = totalPages - 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(
    BuildContext context,
    ProductProvider productProvider,
    List<ProductAttribute>? attributes,
  ) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: theme.primaryColor.withAlpha(10),
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Sizes.radius_8)),
      ),
      child: Row(
        children: [
          Text(
            'products'.tr(),
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'refresh'.tr(),
            onPressed: () {
              productProvider.fetchProducts();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildTableBody(
    BuildContext context,
    ProductProvider productProvider,
    List<ProductAttribute>? attributes,
    List<dynamic> currentPageItems,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final nameWidth = constraints.maxWidth * 0.20;
        final quantityWidth = Sizes.width_100;
        final priceWidth = Sizes.width_120;
        final reservationPriceWidth = enableReservation ? Sizes.width_120 : 0.0;
        final actionWidth = Sizes.width_80;

        double baseWidthForAttributesAndId = nameWidth +
            quantityWidth +
            priceWidth +
            reservationPriceWidth +
            actionWidth;
        final idWidth = Sizes.width_100;
        baseWidthForAttributesAndId += idWidth;

        final remainingWidth =
            constraints.maxWidth - baseWidthForAttributesAndId;
        final attributeWidth = attributes != null && attributes.isNotEmpty
            ? (remainingWidth > 0
                ? remainingWidth / attributes.length
                : Sizes.width_100)
            : 0.0;

        return Stack(
          children: [
            Scrollbar(
              controller: _horizontalScrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _horizontalScrollController,
                scrollDirection: Axis.horizontal,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(Sizes.radius_8)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          border: Border(
                              bottom: BorderSide(color: Colors.grey[300]!)),
                        ),
                        child: Row(
                          children: [
                            _buildHeaderCell('productNameHeader'.tr(),
                                nameWidth, true, 'name', productProvider),
                            _buildHeaderCell('quantity'.tr(), quantityWidth,
                                true, 'quantity', productProvider),
                            _buildHeaderCell('price'.tr(), priceWidth, true,
                                'salePrice', productProvider),
                            if (enableReservation)
                              _buildHeaderCell(
                                  'reservationPrice'.tr(),
                                  reservationPriceWidth,
                                  true,
                                  'reservationPrice',
                                  productProvider),
                            if (attributes != null)
                              ...attributes.map((attr) => _buildHeaderCell(
                                  attr.name,
                                  attributeWidth,
                                  true,
                                  'attributes.${attr.name}',
                                  productProvider)),
                            _buildHeaderCell(
                                'actions'.tr(), actionWidth, false, '', null),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Scrollbar(
                          controller: _verticalScrollController,
                          thumbVisibility: true,
                          child: SingleChildScrollView(
                            controller: _verticalScrollController,
                            child: Column(
                              children: currentPageItems.map((item) {
                                return Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                        bottom: BorderSide(
                                            color: Colors.grey[200]!)),
                                  ),
                                  child: Row(
                                    children: [
                                      _buildDataCell(item.name, nameWidth),
                                      _buildDataCell(item.quantity.toString(),
                                          quantityWidth,
                                          textAlign: TextAlign.center),
                                      _buildDataCell(
                                          numberFormatter
                                              .format(item.salePrice),
                                          priceWidth,
                                          textAlign: TextAlign.right),
                                      if (enableReservation)
                                        _buildDataCell(
                                            numberFormatter
                                                .format(item.reservationPrice),
                                            reservationPriceWidth,
                                            textAlign: TextAlign.right),
                                      if (attributes != null)
                                        ...attributes.map((attr) {
                                          final value =
                                              item.attributes?[attr.key];
                                          return _buildDataCell(
                                              value?.toString() ?? '-',
                                              attributeWidth,
                                              textAlign: TextAlign.center);
                                        }),
                                      _buildActionCell(item, actionWidth),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeaderCell(String title, double width, bool sortable,
      String field, ProductProvider? provider) {
    final theme = Theme.of(context);
    return Container(
      width: width,
      height: Sizes.height_56,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(
          right: BorderSide(color: Colors.grey[300]!),
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_8),
        child: sortable && provider != null
            ? _buildSortableHeader(title, field, provider)
            : Align(
                alignment: Alignment.centerRight,
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
      ),
    );
  }

  Widget _buildSortableHeader(
      String title, String field, ProductProvider provider) {
    final theme = Theme.of(context);
    final isSorted = provider.sortField == field;
    final isAscending = provider.sortAscending;

    return InkWell(
      onTap: () => provider.sortProducts(field),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              title,
              style: theme.textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isSorted)
            Icon(
              isAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: Sizes.iconSize_16,
              color: theme.primaryColor,
            ),
        ],
      ),
    );
  }

  Widget _buildDataCell(dynamic text, double width,
      {TextAlign textAlign = TextAlign.left}) {
    return Container(
      width: width,
      height: Sizes.height_56,
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_8),
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Align(
        alignment: textAlign == TextAlign.right
            ? Alignment.centerRight
            : (textAlign == TextAlign.center
                ? Alignment.center
                : Alignment.centerLeft),
        child: Text(
          text.toString(),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildActionCell(dynamic item, double width) {
    return Container(
      width: width,
      height: Sizes.height_56,
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ProtectedWidget(
            permissionKey: AppPermissions.actionProductEdit,
            child: IconButton(
              icon: Icon(Icons.edit,
                  size: Sizes.iconSize_20, color: Colors.orange),
              onPressed: () {
                navigateTo('/product-form', extra: item.id);
              },
              tooltip: 'edit_product'.tr(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableFooter(
      BuildContext context, ProductProvider productProvider) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius:
            BorderRadius.vertical(bottom: Radius.circular(Sizes.radius_8)),
      ),
      child: Row(
        children: [
          Text(
            'productCount'.tr() +
                ': ${productProvider.filteredProducts.length}',
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 8),
          Text('|', style: theme.textTheme.bodyMedium),
          const SizedBox(width: 8),
          if (productProvider.filteredProducts.isNotEmpty)
            RichText(
              text: TextSpan(
                style: theme.textTheme.bodyMedium,
                children: [
                  TextSpan(
                    text: 'total'.tr() + ': ',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  TextSpan(
                    text: numberFormatter
                        .format(productProvider.productTotalAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
