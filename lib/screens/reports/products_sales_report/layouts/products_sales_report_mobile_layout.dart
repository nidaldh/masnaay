import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';
import 'package:mahaly/screens/reports/products_sales_report/widgets/products_sales_date_range_selector.dart';

class ProductsSalesReportMobileLayout extends StatefulWidget {
  final bool isLoading;
  final ProductsSalesModel? productSalesSummaries;
  final DateTime startDate;
  final DateTime endDate;
  final String sortedBy;
  final bool isSortedByQuantityAsc;
  final bool isSortedByTotalAsc;
  final bool isSortedByAvgPriceAsc;
  final Function(DateTime) onStartDateChanged;
  final Function(DateTime) onEndDateChanged;
  final VoidCallback onSortByQuantity;
  final VoidCallback onSortByTotal;
  final VoidCallback onSortByAvgPrice;
  final Function(ProductSaleModel) calculateAveragePrice;
  final Function(num) formatCurrency;

  const ProductsSalesReportMobileLayout({
    super.key,
    required this.isLoading,
    required this.productSalesSummaries,
    required this.startDate,
    required this.endDate,
    required this.sortedBy,
    required this.isSortedByQuantityAsc,
    required this.isSortedByTotalAsc,
    required this.isSortedByAvgPriceAsc,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onSortByQuantity,
    required this.onSortByTotal,
    required this.onSortByAvgPrice,
    required this.calculateAveragePrice,
    required this.formatCurrency,
  });

  @override
  State<ProductsSalesReportMobileLayout> createState() =>
      _ProductsSalesReportMobileLayoutState();
}

class _ProductsSalesReportMobileLayoutState
    extends State<ProductsSalesReportMobileLayout> {
  late DateTime _stagedStartDate;
  late DateTime _stagedEndDate;
  int _currentPage = 1;
  int _rowsPerPage = 50;

  @override
  void initState() {
    super.initState();
    _stagedStartDate = widget.startDate;
    _stagedEndDate = widget.endDate;
  }

  @override
  void didUpdateWidget(covariant ProductsSalesReportMobileLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startDate != oldWidget.startDate) {
      setState(() {
        _stagedStartDate = widget.startDate;
      });
    }
    if (widget.endDate != oldWidget.endDate) {
      setState(() {
        _stagedEndDate = widget.endDate;
      });
    }
    if (widget.productSalesSummaries != oldWidget.productSalesSummaries) {
      setState(() {
        _currentPage = 1;
      });
    }
  }

  void _applyDateFilter() {
    widget.onStartDateChanged(_stagedStartDate);
    widget.onEndDateChanged(_stagedEndDate);
  }

  void _showProductDetails(BuildContext context, ProductSaleModel product) {
    // Haptic feedback for mobile
    HapticFeedback.lightImpact();

    context.push(
      '/product/${product.productId}/sales-report',
      extra: product.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.productSalesSummaries == null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Text(
            'noSalesDataAvailable'.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProductsSalesDateRangeSelector(
            startDate: _stagedStartDate,
            endDate: _stagedEndDate,
            onStartDateChanged: (date) {
              setState(() {
                _stagedStartDate = date;
              });
            },
            onEndDateChanged: (date) {
              setState(() {
                _stagedEndDate = date;
              });
            },
            onApplyFilter: _applyDateFilter,
          ),
          _buildProductsList(context),
          if (widget.productSalesSummaries != null &&
              widget.productSalesSummaries!.productsSales.length > _rowsPerPage)
            _buildPaginationControls(context),
        ],
      ),
    );
  }

  Widget _buildProductsList(BuildContext context) {
    final products = widget.productSalesSummaries?.productsSales ?? [];
    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_24),
          child: Text(
            'noDataToDisplay'.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ),
      );
    }

    final int totalRows = products.length;
    final int startIndex = (_currentPage - 1) * _rowsPerPage;
    final int endIndex = startIndex + _rowsPerPage > totalRows
        ? totalRows
        : startIndex + _rowsPerPage;

    final List<ProductSaleModel> paginatedProducts =
        products.sublist(startIndex, endIndex);

    return Column(
      children: [
        // Sort options in a compact row
        _buildSortOptions(context),
        // Product cards list
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: paginatedProducts.length,
          itemBuilder: (context, index) {
            final product = paginatedProducts[index];
            return _buildProductCard(context, product, index);
          },
        ),
      ],
    );
  }

  Widget _buildPaginationControls(BuildContext context) {
    final int totalRows = widget.productSalesSummaries!.productsSales.length;
    final int totalPages = (totalRows / _rowsPerPage).ceil();

    return PaginationControls(
      currentPage: _currentPage - 1,
      // Convert to 0-based index
      totalPages: totalPages,
      onPageChanged: (page) {
        HapticFeedback.lightImpact();
        setState(() {
          _currentPage = page + 1; // Convert back to 1-based index
        });
      },
      rowsPerPage: _rowsPerPage,
      onRowsPerPageChanged: (newValue) {
        setState(() {
          _rowsPerPage = newValue;
          _currentPage = 1;
        });
      },
      totalItems: totalRows,
      currentItemsCount: _getCurrentPageProducts().length,
    );
  }

  List<ProductSaleModel> _getCurrentPageProducts() {
    final products = widget.productSalesSummaries?.productsSales ?? [];
    final int startIndex = (_currentPage - 1) * _rowsPerPage;
    final int endIndex = startIndex + _rowsPerPage > products.length
        ? products.length
        : startIndex + _rowsPerPage;

    return products.sublist(startIndex, endIndex);
  }

  Widget _buildSortOptions(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSortButton(
              context,
              'quantity'.tr(),
              widget.sortedBy == 'quantity',
              widget.isSortedByQuantityAsc,
              widget.onSortByQuantity,
            ),
            _buildSortButton(
              context,
              'total'.tr(),
              widget.sortedBy == 'total',
              widget.isSortedByTotalAsc,
              widget.onSortByTotal,
            ),
            _buildSortButton(
              context,
              'averagePrice'.tr(),
              widget.sortedBy == 'averagePrice',
              widget.isSortedByAvgPriceAsc,
              widget.onSortByAvgPrice,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortButton(BuildContext context, String label, bool isActive,
      bool isAscending, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(Sizes.radius_8),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.horizontal_16,
          vertical: Sizes.vertical_8,
        ),
        decoration: BoxDecoration(
          color: isActive ? Theme.of(context).primaryColor.withAlpha(20) : null,
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          border: isActive
              ? Border.all(color: Theme.of(context).primaryColor, width: 1)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: Sizes.textSize_12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? Theme.of(context).primaryColor : null,
              ),
            ),
            if (isActive) ...[
              SizedBox(width: Sizes.width_4),
              Icon(
                isAscending
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                size: Sizes.iconSize_16,
                color: Theme.of(context).primaryColor,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(
      BuildContext context, ProductSaleModel product, int index) {
    final avgPrice = widget.calculateAveragePrice(product);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: InkWell(
        onTap: () => _showProductDetails(context, product),
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.horizontal_16,
            vertical: Sizes.vertical_4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product name
              Text(
                product.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricItem(
                      context,
                      'quantity'.tr(),
                      product.totalQuantity.toString(),
                      Colors.blue[700]!,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      context,
                      'averagePrice'.tr(),
                      widget.formatCurrency(avgPrice),
                      Colors.purple[700]!,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      context,
                      'total'.tr(),
                      widget.formatCurrency(product.totalSales),
                      Colors.green[700]!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem(
      BuildContext context, String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Sizes.textSize_12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: Sizes.height_2),
        Text(
          value,
          style: TextStyle(
            fontSize: Sizes.textSize_14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
