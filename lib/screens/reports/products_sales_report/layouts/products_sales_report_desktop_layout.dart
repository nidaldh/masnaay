import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/screens/reports/products_sales_report/widgets/products_sales_summary_card.dart';
import 'package:mahaly/screens/reports/products_sales_report/widgets/products_sales_data_table.dart';
import 'package:mahaly/screens/reports/products_sales_report/widgets/products_sales_date_range_selector.dart';
import 'package:mahaly/screens/reports/products_sales_report/widgets/products_sales_pagination_wrapper.dart';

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
  Set<String> _selectedProductIds = {};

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
        _selectedProductIds.clear();
      });
    }
  }

  void _applyDateFilter() {
    widget.onStartDateChanged(_stagedStartDate);
    widget.onEndDateChanged(_stagedEndDate);
  }

  void _showProductDetails(BuildContext context, ProductSaleModel product) {
    context.push(
      '/product/${product.productId}/sales-report',
      extra: product.name,
    );
  }

  void _handleKeyboardShortcuts(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.isControlPressed) {
        switch (event.logicalKey.keyLabel) {
          case 'A':
            _selectAllProducts();
            break;
          case 'C':
            _copySelectedData();
            break;
        }
      } else if (event.logicalKey.keyLabel == 'Escape') {
        _clearSelection();
      }
    }
  }

  void _selectAllProducts() {
    setState(() {
      if (_selectedProductIds.length == _getPaginatedProducts().length) {
        _selectedProductIds.clear();
      } else {
        _selectedProductIds =
            _getPaginatedProducts().map((product) => product.productId).toSet();
      }
    });
  }

  void _copySelectedData() {
    if (_selectedProductIds.isEmpty) return;

    final selectedProducts = _getPaginatedProducts()
        .where((product) => _selectedProductIds.contains(product.productId))
        .toList();

    final csvData = _generateCSVData(selectedProducts);
    Clipboard.setData(ClipboardData(text: csvData));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('Copied ${selectedProducts.length} products to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _generateCSVData(List<ProductSaleModel> products) {
    final buffer = StringBuffer();
    buffer.writeln('Product,Quantity,Average Price,Total Sales');

    for (final product in products) {
      final avgPrice = widget.calculateAveragePrice(product);
      buffer.writeln(
          '${product.name},${product.totalQuantity},${widget.formatCurrency(avgPrice)},${widget.formatCurrency(product.totalSales)}');
    }

    return buffer.toString();
  }

  void _clearSelection() {
    setState(() {
      _selectedProductIds.clear();
    });
  }

  void _toggleProductSelection(String productId) {
    setState(() {
      if (_selectedProductIds.contains(productId)) {
        _selectedProductIds.remove(productId);
      } else {
        _selectedProductIds.add(productId);
      }
    });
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

    return RawKeyboardListener(
      focusNode: FocusNode(),
      onKey: _handleKeyboardShortcuts,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            SizedBox(height: Sizes.height_24),
            ProductsSalesDataTable(
              products: _getPaginatedProducts(),
              sortedBy: widget.sortedBy,
              isSortedByQuantityAsc: widget.isSortedByQuantityAsc,
              isSortedByTotalAsc: widget.isSortedByTotalAsc,
              isSortedByAvgPriceAsc: widget.isSortedByAvgPriceAsc,
              selectedProductIds: _selectedProductIds,
              calculateAveragePrice: widget.calculateAveragePrice,
              formatCurrency: widget.formatCurrency,
              onProductTap: (product) => _showProductDetails(context, product),
              onSortByQuantity: widget.onSortByQuantity,
              onSortByTotal: widget.onSortByTotal,
              onSortByAvgPrice: widget.onSortByAvgPrice,
              onToggleProductSelection: _toggleProductSelection,
              onSelectAllProducts: _selectAllProducts,
            ),
            if (widget.productSalesSummaries!.productsSales.isNotEmpty) ...[
              SizedBox(height: Sizes.height_24),
              ProductsSalesPaginationWrapper(
                currentPage: _currentPage - 1,
                totalPages:
                    (widget.productSalesSummaries!.productsSales.length /
                            _rowsPerPage)
                        .ceil(),
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page + 1;
                  });
                },
                rowsPerPage: _rowsPerPage,
                onRowsPerPageChanged: (newValue) {
                  setState(() {
                    _rowsPerPage = newValue;
                    _currentPage = 1;
                  });
                },
                totalItems: widget.productSalesSummaries!.productsSales.length,
                currentItemsCount: _getPaginatedProducts().length,
              ),
            ],
          ],
        ),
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
            child: ProductsSalesSummaryCard(
              productSalesSummaries: widget.productSalesSummaries,
              formatCurrency: widget.formatCurrency,
            ),
          ),
        SizedBox(width: Sizes.width_24),
        // Date range selector
        Expanded(
          flex: 3,
          child: ProductsSalesDateRangeSelectorDesktop(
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
        ),
      ],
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
