import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/common/date_preset_row.dart';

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
  final int _rowsPerPage = 50;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildDateRangeSelector(context),
          SizedBox(height: Sizes.height_16),
          // Products list
          _buildProductsList(context),
          if (widget.productSalesSummaries != null &&
              widget.productSalesSummaries!.productsSales.length > _rowsPerPage)
            _buildPaginationControls(),
        ],
      ),
    );
  }

  Widget _buildDateRangeSelector(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DateDropdowns(
              title: 'startDate'.tr(),
              selectedDate: _stagedStartDate,
              onDateChanged: (date) {
                if (date != null) {
                  setState(() {
                    _stagedStartDate = date;
                  });
                }
              },
            ),
            DateDropdowns(
              title: 'endDate'.tr(),
              selectedDate: _stagedEndDate,
              onDateChanged: (date) {
                if (date != null) {
                  setState(() {
                    _stagedEndDate = date;
                  });
                }
              },
            ),
            SizedBox(height: Sizes.height_16),
            DatePresetRow(
              onDateRangeSelected: (range) {
                setState(() {
                  _stagedStartDate = range.start;
                  _stagedEndDate = range.end;
                });
                _applyDateFilter();
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: _applyDateFilter,
                child: Text('applyFilter'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsList(BuildContext context) {
    final products = widget.productSalesSummaries?.productsSales ?? [];
    if (products.isEmpty) {
      return Center(child: Text('noDataToDisplay'.tr()));
    }

    final int totalRows = products.length;

    final int startIndex = (_currentPage - 1) * _rowsPerPage;
    final int endIndex = startIndex + _rowsPerPage > totalRows
        ? totalRows
        : startIndex + _rowsPerPage;

    final List<ProductSaleModel> paginatedProducts =
        products.sublist(startIndex, endIndex);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text('product'.tr(),
                      style: Theme.of(context).textTheme.titleSmall),
                ),
                Expanded(
                  flex: 1,
                  child: _buildSortableHeader(
                    'quantity'.tr(),
                    widget.sortedBy == 'quantity',
                    widget.isSortedByQuantityAsc,
                    widget.onSortByQuantity,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: _buildSortableHeader(
                    'averagePrice'.tr(),
                    widget.sortedBy == 'average',
                    widget.isSortedByAvgPriceAsc,
                    widget.onSortByAvgPrice,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: _buildSortableHeader(
                    'total'.tr(),
                    widget.sortedBy == 'total',
                    widget.isSortedByTotalAsc,
                    widget.onSortByTotal,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),
          // Product list items
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: paginatedProducts.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              thickness: 1,
              color: Colors.grey[200],
            ),
            itemBuilder: (context, index) {
              final product = paginatedProducts[index];
              final avgPrice = widget.calculateAveragePrice(product);

              return InkWell(
                onTap: () {
                  context.push(
                    '/product/${product.productId}/sales-report',
                    extra: product.name,
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: Sizes.vertical_10,
                    horizontal: Sizes.horizontal_16,
                  ),
                  color: index.isEven ? Colors.grey.withAlpha(30) : null,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          product.name,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          product.totalQuantity.toString(),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          widget.formatCurrency(avgPrice),
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: Colors.blue[800]),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          widget.formatCurrency(product.totalSales),
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSortableHeader(
    String title,
    bool isSortedByThisColumn,
    bool isAscending,
    VoidCallback onSort,
  ) {
    return InkWell(
      onTap: onSort,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: Sizes.width_5),
          if (isSortedByThisColumn)
            Icon(
              isAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: Sizes.iconSize_10,
            ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls() {
    final int totalRows = widget.productSalesSummaries!.productsSales.length;
    final int totalPages = (totalRows / _rowsPerPage).ceil();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.first_page),
          onPressed: _currentPage > 1
              ? () => setState(() {
                    _currentPage = 1;
                  })
              : null,
        ),
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: _currentPage > 1
              ? () => setState(() {
                    _currentPage--;
                  })
              : null,
        ),
        Text('pageInfo'
            .tr(args: [_currentPage.toString(), totalPages.toString()])),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: _currentPage < totalPages
              ? () => setState(() {
                    _currentPage++;
                  })
              : null,
        ),
        IconButton(
          icon: const Icon(Icons.last_page),
          onPressed: _currentPage < totalPages
              ? () => setState(() {
                    _currentPage = totalPages;
                  })
              : null,
        ),
      ],
    );
  }
}
