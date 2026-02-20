import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:go_router/go_router.dart';

class ProductsSalesReportMobileLayout extends StatelessWidget {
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
    Key? key,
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
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (productSalesSummaries == null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Text(
            'لا توجد بيانات مبيعات متاحة',
            style: TextStyle(
              fontSize: Sizes.textSize_16,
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
          SizedBox(height: Sizes.height_16),
          // Date range selector
          _buildDateRangeSelector(context),
          SizedBox(height: Sizes.height_16),
          // Products list
          _buildProductsList(context),
        ],
      ),
    );
  }

  Widget _buildDateRangeSelector(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الفترة الزمنية:',
          style: TextStyle(
            fontSize: Sizes.textSize_16,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey[800],
          ),
        ),
        SizedBox(height: Sizes.height_8),
        Row(
          children: [
            _buildDateSelector('من', startDate, onStartDateChanged),
            SizedBox(width: Sizes.width_12),
            _buildDateSelector('إلى', endDate, onEndDateChanged),
          ],
        ),
      ],
    );
  }

  Widget _buildDateSelector(
      String label, DateTime selectedDate, Function(DateTime) onDateChanged) {
    return Expanded(
      child: GestureDetector(
        onTap: () async {
          final picked = await showDatePicker(
            context: GlobalKey().currentContext!,
            initialDate: selectedDate,
            firstDate: DateTime(2020),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (picked != null) {
            onDateChanged(picked);
          }
        },
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.horizontal_16,
            vertical: Sizes.vertical_10,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Sizes.radius_8),
            border: Border.all(color: Colors.blueGrey[200]!),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: Sizes.textSize_14,
                  color: Colors.blueGrey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  Text(
                    dateFormatter.format(selectedDate),
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                      color: Colors.blueGrey[800],
                    ),
                  ),
                  SizedBox(width: Sizes.width_8),
                  Icon(Icons.calendar_today,
                      color: Colors.blueGrey[600], size: Sizes.iconSize_10),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductsList(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Column(
        children: [
          // Header row with sortable columns
          Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'المنتج',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: _buildSortableHeader(
                    'الكمية',
                    sortedBy == 'quantity',
                    isSortedByQuantityAsc,
                    onSortByQuantity,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: _buildSortableHeader(
                    'متوسط',
                    sortedBy == 'average',
                    isSortedByAvgPriceAsc,
                    onSortByAvgPrice,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: _buildSortableHeader(
                    'المجموع',
                    sortedBy == 'total',
                    isSortedByTotalAsc,
                    onSortByTotal,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),
          // Product list items
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: productSalesSummaries!.productsSales.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              thickness: 1,
              color: Colors.grey[200],
            ),
            itemBuilder: (context, index) {
              final product = productSalesSummaries!.productsSales[index];
              final avgPrice = calculateAveragePrice(product);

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
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          product.totalQuantity.toString(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          formatCurrency(avgPrice),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.blue[800]),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          formatCurrency(product.totalSales),
                          textAlign: TextAlign.right,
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
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold),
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
}
