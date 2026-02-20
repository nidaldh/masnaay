import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/sliver_app_bar_delegate.dart';
import 'package:mahaly/utils/sizes.dart';

class ProductsSalesReportScreen extends StatefulWidget {
  const ProductsSalesReportScreen({super.key});

  @override
  _ProductsSalesReportScreenState createState() =>
      _ProductsSalesReportScreenState();
}

class _ProductsSalesReportScreenState extends State<ProductsSalesReportScreen> {
  bool isLoading = false;
  ProductsSalesModel? productSalesSummaries;
  DateTime startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime endDate = DateTime.now();
  bool isSortedByQuantityAsc = true;
  bool isSortedByTotalAsc = true;

  @override
  void initState() {
    super.initState();
    fetchProductSalesSummaries();
  }

  Future<void> fetchProductSalesSummaries() async {
    setState(() {
      isLoading = true;
    });
    try {
      final queryParameters = <String, dynamic>{};
      queryParameters['start_date'] =
          dateFormatter.format(startDate);
      queryParameters['end_date'] = dateFormatter.format(endDate);
      final response = await ApiService().getRequest(
        '/api/products/sales',
        query: queryParameters,
      );
      if (response.statusCode == 200) {
        setState(() {
          productSalesSummaries = ProductsSalesModel.fromJson(response.data);
        });
      } else {
        errorSnackBar('فشل في استرجاع بيانات المبيعات');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      errorSnackBar('حدث خطأ أثناء جلب بيانات المبيعات. حاول مرة أخرى.');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  String formatCurrency(num amount) {
    final formatCurrency = NumberFormat.currency(symbol: '₪');
    return formatCurrency.format(amount);
  }

  Widget _buildSummarySection() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      color: Colors.blueGrey[50],
      child: Padding(
        padding: EdgeInsets.only(
          top: Sizes.paddingAll_8,
          bottom: Sizes.paddingAll_8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem('إجمالي المبيعات',
                formatCurrency(productSalesSummaries!.totalSales)),
            _buildSummaryItem('إجمالي الكمية',
                productSalesSummaries!.totalQuantity.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: Sizes.textSize_14,
            color: Colors.grey[700],
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: Sizes.height_8),
        Text(
          value,
          style: TextStyle(
            fontSize: Sizes.textSize_18,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector(String label, DateTime selectedDate) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: selectedDate,
          firstDate: DateTime(2024),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          setState(() {
            if (label == 'من') {
              startDate = picked;
            } else {
              endDate = picked;
            }
          });
          fetchProductSalesSummaries();
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: Sizes.vertical_10),
        decoration: BoxDecoration(
          color: Colors.blueGrey[50],
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          border: Border.all(color: Colors.blueGrey[200]!),
        ),
        child: Row(
          children: [
            Text(
              '$label: ${dateFormatter.format(selectedDate)}',
              style: TextStyle(
                  fontSize: Sizes.textSize_16, color: Colors.blueGrey[800]),
            ),
            Icon(Icons.calendar_today, color: Colors.blueGrey[600]),
          ],
        ),
      ),
    );
  }

  void _sortByQuantity() {
    setState(() {
      isSortedByQuantityAsc = !isSortedByQuantityAsc;
      productSalesSummaries!.productsSales.sort((a, b) => isSortedByQuantityAsc
          ? a.totalQuantity.compareTo(b.totalQuantity)
          : b.totalQuantity.compareTo(a.totalQuantity));
    });
  }

  void _sortByTotal() {
    setState(() {
      isSortedByTotalAsc = !isSortedByTotalAsc;
      productSalesSummaries!.productsSales.sort((a, b) => isSortedByTotalAsc
          ? a.totalSales.compareTo(b.totalSales)
          : b.totalSales.compareTo(a.totalSales));
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'تقرير مبيعات المنتجات',
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : productSalesSummaries == null
              ? Center(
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
                )
              : Column(
                  children: [
                    // _buildSummarySection(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildDateSelector('من', startDate),
                        _buildDateSelector('إلى', endDate),
                      ],
                    ),
                    Expanded(
                      child: CustomScrollView(
                        shrinkWrap: true,
                        slivers: [
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: SliverAppBarDelegate(
                              minHeight: Sizes.height_40,
                              maxHeight: Sizes.height_40,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.blueGrey[800],
                                  border: Border(
                                    bottom:
                                        BorderSide(color: Colors.grey[300]!),
                                  ),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: Sizes.horizontal_16,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: const Text(
                                        'المنتج',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: GestureDetector(
                                        onTap: _sortByQuantity,
                                        child: Row(
                                          children: [
                                            const Text(
                                              'الكمية',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Icon(
                                              isSortedByQuantityAsc
                                                  ? Icons.arrow_upward
                                                  : Icons.arrow_downward,
                                              color: Colors.white,
                                              size: Sizes.iconSize_10,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: GestureDetector(
                                        onTap: _sortByTotal,
                                        child: Row(
                                          children: [
                                            const Text(
                                              'المجموع',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Icon(
                                              isSortedByTotalAsc
                                                  ? Icons.arrow_upward
                                                  : Icons.arrow_downward,
                                              color: Colors.white,
                                              size: Sizes.iconSize_10,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final summary =
                                    productSalesSummaries!.productsSales[index];
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: Sizes.horizontal_16,
                                      vertical: Sizes.vertical_5),
                                  decoration: BoxDecoration(
                                    color: index % 2 == 0
                                        ? Colors.grey[100]
                                        : Colors.white,
                                    border: Border(
                                      bottom:
                                          BorderSide(color: Colors.grey[300]!),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          summary.name,
                                          style: TextStyle(
                                            fontSize: Sizes.textSize_14,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          summary.totalQuantity.toString(),
                                          style: TextStyle(
                                            fontSize: Sizes.textSize_14,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          formatCurrency(summary.totalSales),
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
                              childCount:
                                  productSalesSummaries!.productsSales.length,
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
