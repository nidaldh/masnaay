import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:go_router/go_router.dart';

class ProductsSalesReportDesktopLayout extends StatelessWidget {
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
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with stats and date selector
            _buildHeader(context),
            SizedBox(height: Sizes.height_20),
            // Data table with responsive width
            _buildDataTable(context),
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
        if (productSalesSummaries != null)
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

    for (var product in productSalesSummaries!.productsSales) {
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
              'ملخص المبيعات',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[800],
              ),
            ),
            Divider(height: Sizes.height_24),
            _buildStatItem('إجمالي المبيعات', formatCurrency(totalSales),
                Icons.money, Colors.green[700]!),
            SizedBox(height: Sizes.height_12),
            _buildStatItem(
                'عدد المنتجات',
                productSalesSummaries!.productsSales.length.toString(),
                Icons.category,
                Colors.purple[700]!),
            SizedBox(height: Sizes.height_12),
            _buildStatItem('إجمالي الكميات المباعة', totalItems.toString(),
                Icons.shopping_cart, Colors.blue[700]!),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(Sizes.paddingAll_8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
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
                style: TextStyle(
                  fontSize: Sizes.textSize_12,
                  color: Colors.blueGrey[600],
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: Sizes.textSize_16,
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
              'نطاق التقرير',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[800],
              ),
            ),
            SizedBox(height: Sizes.height_16),
            Row(
              children: [
                _buildDateSelector('تاريخ البداية', startDate,
                    (date) => onStartDateChanged(date)),
                SizedBox(width: Sizes.width_16),
                _buildDateSelector(
                    'تاريخ النهاية', endDate, (date) => onEndDateChanged(date)),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            // Quick date presets
            Wrap(
              spacing: Sizes.width_8,
              runSpacing: Sizes.height_8,
              children: [
                _buildDatePreset(context, 'اليوم', () => _selectToday()),
                _buildDatePreset(
                    context, 'هذا الأسبوع', () => _selectThisWeek()),
                _buildDatePreset(
                    context, 'هذا الشهر', () => _selectThisMonth()),
                _buildDatePreset(context, 'هذا العام', () => _selectThisYear()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _selectToday() {
    final today = DateTime.now();
    onStartDateChanged(today);
    onEndDateChanged(today);
  }

  void _selectThisWeek() {
    final now = DateTime.now();
    final firstDayOfWeek = now.subtract(Duration(days: now.weekday - 1));
    onStartDateChanged(firstDayOfWeek);
    onEndDateChanged(now);
  }

  void _selectThisMonth() {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    onStartDateChanged(firstDayOfMonth);
    onEndDateChanged(now);
  }

  void _selectThisYear() {
    final now = DateTime.now();
    final firstDayOfYear = DateTime(now.year, 1, 1);
    onStartDateChanged(firstDayOfYear);
    onEndDateChanged(now);
  }

  Widget _buildDatePreset(
      BuildContext context, String label, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueGrey[50],
        foregroundColor: Colors.blueGrey[800],
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.horizontal_16,
          vertical: Sizes.vertical_6,
        ),
        elevation: 0,
      ),
      child: Text(label),
    );
  }

  Widget _buildDateSelector(
      String label, DateTime selectedDate, Function(DateTime) onDateChanged) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              color: Colors.blueGrey[600],
            ),
          ),
          SizedBox(height: Sizes.height_8),
          InkWell(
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
                vertical: Sizes.vertical_12,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Sizes.radius_8),
                border: Border.all(color: Colors.blueGrey[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today,
                      color: Colors.blueGrey[600], size: Sizes.iconSize_16),
                  SizedBox(width: Sizes.width_12),
                  Text(
                    dateFormatter.format(selectedDate),
                    style: TextStyle(
                      fontSize: Sizes.textSize_16,
                      color: Colors.blueGrey[800],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataTable(BuildContext context) {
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
            headingRowColor: MaterialStateColor.resolveWith(
                (states) => Colors.blueGrey.withOpacity(0.1)),
            headingRowHeight: 50,
            dataRowHeight: 56,
            border: TableBorder.all(color: Colors.grey.shade300),
            columns: [
              DataColumn(
                label: Expanded(
                  child: Text(
                    'المنتج',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              DataColumn(
                label: InkWell(
                  onTap: onSortByQuantity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'الكمية',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: Sizes.width_5),
                      if (sortedBy == 'quantity')
                        Icon(
                          isSortedByQuantityAsc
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
                  onTap: onSortByAvgPrice,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'متوسط السعر',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: Sizes.width_5),
                      if (sortedBy == 'average')
                        Icon(
                          isSortedByAvgPriceAsc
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
                  onTap: onSortByTotal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'المجموع',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: Sizes.width_5),
                      if (sortedBy == 'total')
                        Icon(
                          isSortedByTotalAsc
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
                  'الإجراءات',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
            rows: productSalesSummaries!.productsSales
                .asMap()
                .entries
                .map((entry) {
              final ProductSaleModel summary = entry.value;
              final avgPrice = calculateAveragePrice(summary);

              return DataRow(
                color: MaterialStateProperty.resolveWith<Color?>(
                  (Set<MaterialState> states) {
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
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      summary.totalQuantity.toString(),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  DataCell(
                    Text(
                      formatCurrency(avgPrice),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.blue[800]),
                    ),
                  ),
                  DataCell(
                    Text(
                      formatCurrency(summary.totalSales),
                      textAlign: TextAlign.right,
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
                          tooltip: 'عرض تفاصيل المبيعات',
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
}
