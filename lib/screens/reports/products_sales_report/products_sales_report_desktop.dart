import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/common/date_preset_row.dart';

class ProductsSalesReportDesktopLayout extends StatefulWidget {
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

  const ProductsSalesReportDesktopLayout({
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
  State<ProductsSalesReportDesktopLayout> createState() =>
      _ProductsSalesReportDesktopLayoutState();
}

class _ProductsSalesReportDesktopLayoutState
    extends State<ProductsSalesReportDesktopLayout> {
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
  void didUpdateWidget(covariant ProductsSalesReportDesktopLayout oldWidget) {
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
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          SizedBox(height: Sizes.height_24),
          _buildDataTable(context),
          if (widget.productSalesSummaries!.productsSales.isNotEmpty) ...[
            SizedBox(height: Sizes.height_24),
            Container(
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).dividerColor,
                    width: 1,
                  ),
                ),
              ),
              child: PaginationControls(
                currentPage: _currentPage - 1,
                // Adjust for 0-based index
                totalPages:
                    (widget.productSalesSummaries!.productsSales.length /
                            _rowsPerPage)
                        .ceil(),
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page + 1; // Convert back to 1-based index
                  });
                },
                rowsPerPage: _rowsPerPage,
                onRowsPerPageChanged: (newValue) {
                  setState(() {
                    _rowsPerPage = newValue;
                    _currentPage = 1; // Reset to first page (1-based)
                  });
                },
                totalItems: widget.productSalesSummaries!.productsSales.length,
                currentItemsCount: _getPaginatedProducts().length,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary statistics card
        if (widget.productSalesSummaries != null)
          Expanded(
            flex: 2,
            child: _buildSummaryCard(context),
          ),
        SizedBox(width: Sizes.width_24),
        // Date range selector
        Expanded(
          flex: 3,
          child: _buildDateSelectors(context),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    // Calculate total values for summary
    double totalSales = 0;
    int totalItems = 0;

    for (var product in widget.productSalesSummaries!.productsSales) {
      totalSales += product.totalSales;
      totalItems += product.totalQuantity;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'salesSummary'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[800],
                  ),
            ),
            Divider(height: Sizes.height_24),
            _buildStatItem(
                context,
                'totalSales'.tr(),
                widget.formatCurrency(totalSales),
                Icons.money,
                Colors.green[700]!),
            SizedBox(height: Sizes.height_12),
            _buildStatItem(
                context,
                'productCount'.tr(),
                widget.productSalesSummaries!.productsSales.length.toString(),
                Icons.category,
                Colors.purple[700]!),
            SizedBox(height: Sizes.height_12),
            _buildStatItem(context, 'totalQuantitySold'.tr(),
                totalItems.toString(), Icons.shopping_cart, Colors.blue[700]!),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value,
      IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(Sizes.paddingAll_8),
          decoration: BoxDecoration(
            color: color.withAlpha(10),
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          child: Icon(icon, color: color, size: Sizes.iconSize_20),
        ),
        SizedBox(width: Sizes.width_12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.blueGrey[600],
                    ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey[800],
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelectors(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'reportRange'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[800],
                  ),
            ),
            SizedBox(height: Sizes.height_16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DateDropdowns(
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
                ),
                SizedBox(width: Sizes.width_16),
                Expanded(
                  child: DateDropdowns(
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
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            // Quick date presets
            DatePresetRow(
              onDateRangeSelected: (range) {
                setState(() {
                  _stagedStartDate = range.start;
                  _stagedEndDate = range.end;
                });
                _applyDateFilter();
              },
              showThisYear: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataTable(BuildContext context) {
    final products = widget.productSalesSummaries?.productsSales ?? [];
    if (products.isEmpty) {
      return Center(child: Text('noDataToDisplay'.tr()));
    }

    final int totalRows = products.length;
    final int totalPages = (totalRows / _rowsPerPage).ceil();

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
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - Sizes.width_48,
          ),
          child: DataTable(
            columnSpacing: 20,
            headingRowColor: WidgetStateColor.resolveWith(
                (states) => Colors.blueGrey.withAlpha(10)),
            headingRowHeight: 50,
            dataRowHeight: 56,
            border: TableBorder.all(color: Colors.grey.shade300),
            columns: [
              DataColumn(
                label: Expanded(
                  child: Text(
                    'product'.tr(),
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              DataColumn(
                label: InkWell(
                  onTap: widget.onSortByQuantity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'quantity'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: Sizes.width_5),
                      if (widget.sortedBy == 'quantity')
                        Icon(
                          widget.isSortedByQuantityAsc
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          size: Sizes.iconSize_10,
                        ),
                    ],
                  ),
                ),
              ),
              DataColumn(
                label: InkWell(
                  onTap: widget.onSortByAvgPrice,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'averagePrice'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: Sizes.width_5),
                      if (widget.sortedBy == 'average')
                        Icon(
                          widget.isSortedByAvgPriceAsc
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          size: Sizes.iconSize_10,
                        ),
                    ],
                  ),
                ),
              ),
              DataColumn(
                label: InkWell(
                  onTap: widget.onSortByTotal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'total'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: Sizes.width_5),
                      if (widget.sortedBy == 'total')
                        Icon(
                          widget.isSortedByTotalAsc
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          size: Sizes.iconSize_10,
                        ),
                    ],
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'actions'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
            rows: paginatedProducts.asMap().entries.map((entry) {
              final ProductSaleModel summary = entry.value;
              final avgPrice = widget.calculateAveragePrice(summary);

              return DataRow(
                color: WidgetStateProperty.resolveWith<Color?>(
                  (Set<WidgetState> states) {
                    if (entry.key.isEven) {
                      return Colors.grey.withAlpha(60);
                    }
                    return null;
                  },
                ),
                cells: [
                  DataCell(
                    SizedBox(
                      width: 0.3 * MediaQuery.of(context).size.width,
                      child: Text(
                        summary.name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      summary.totalQuantity.toString(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Text(
                      widget.formatCurrency(avgPrice),
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.blue[800]),
                    ),
                  ),
                  DataCell(
                    Text(
                      widget.formatCurrency(summary.totalSales),
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.bar_chart, color: Colors.blue),
                          onPressed: () {
                            context.push(
                              '/product/${summary.productId}/sales-report',
                              extra: summary.name,
                            );
                          },
                          tooltip: 'viewSalesDetails'.tr(),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  List<ProductSaleModel> _getPaginatedProducts() {
    final products = widget.productSalesSummaries?.productsSales ?? [];
    final int startIndex = (_currentPage - 1) * _rowsPerPage;
    final int endIndex = startIndex + _rowsPerPage > products.length
        ? products.length
        : startIndex + _rowsPerPage;

    return products.sublist(startIndex, endIndex);
  }
}
