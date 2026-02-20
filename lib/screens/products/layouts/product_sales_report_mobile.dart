import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sliver_app_bar_delegate.dart';

class ProductSalesReportMobileLayout extends StatelessWidget {
  final bool isLoading;
  final ProductSales? productSales;
  final DateTime startDate;
  final DateTime endDate;
  final String? productName;
  final Function(DateTime) onStartDateChanged;
  final Function(DateTime) onEndDateChanged;
  final Function(num) formatCurrency;

  const ProductSalesReportMobileLayout({
    Key? key,
    required this.isLoading,
    required this.productSales,
    required this.startDate,
    required this.endDate,
    required this.productName,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.formatCurrency,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (productSales == null) {
      return Center(
        child: Text(
          'لا توجد بيانات مبيعات متاحة',
          style: TextStyle(
            fontSize: Sizes.textSize_16,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (productName != null) ...[
            Text(
              productName!,
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_16),
          ],
          // Date selectors
          Row(
            children: [
              _buildDateSelector(context, 'من', startDate, onStartDateChanged),
              SizedBox(width: Sizes.width_12),
              _buildDateSelector(context, 'إلى', endDate, onEndDateChanged),
            ],
          ),
          // Summary section
          _buildSummarySection(),
          // Sales list
          Expanded(
            child: CustomScrollView(
              slivers: [
                _buildTableHeader(),
                _buildSalesList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, String label,
      DateTime selectedDate, Function(DateTime) onDateChanged) {
    return Expanded(
      child: GestureDetector(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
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

  Widget _buildSummarySection() {
    final averagePrice = productSales!.totalQuantity > 0
        ? productSales!.totalSales / productSales!.totalQuantity
        : 0.0;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.symmetric(vertical: Sizes.vertical_10),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem(
              'مجموع المبيعات',
              formatCurrency(productSales!.totalSales),
              Colors.green[700]!,
            ),
            _buildSummaryItem(
              'مجموع الكمية',
              productSales!.totalQuantity.toString(),
              Colors.blue[700]!,
            ),
            _buildSummaryItem(
              'متوسط السعر',
              formatCurrency(averagePrice),
              Colors.purple[700]!,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, Color color) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: Sizes.textSize_14,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: Sizes.height_5),
        Text(
          value,
          style: TextStyle(
            fontSize: Sizes.textSize_18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeader() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: SliverAppBarDelegate(
        minHeight: Sizes.height_40,
        maxHeight: Sizes.height_40,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.blueGrey[800],
            border: Border(
              bottom: BorderSide(color: Colors.grey[300]!),
            ),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.horizontal_16,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Expanded(
                flex: 2,
                child: Text(
                  'التاريخ',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'الكمية',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  ' المجموع',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSalesList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final sale = productSales!.sales[index];
          return Container(
            padding: EdgeInsets.symmetric(
                horizontal: Sizes.horizontal_16, vertical: Sizes.vertical_10),
            decoration: BoxDecoration(
              color: index % 2 == 0 ? Colors.grey[100] : Colors.white,
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    sale.date,
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    sale.quantity.toString(),
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    formatCurrency(sale.totalSales),
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        },
        childCount: productSales!.sales.length,
      ),
    );
  }
}
