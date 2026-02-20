import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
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
  bool isSortedByAvgPriceAsc = true;
  String sortedBy = '';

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
      queryParameters['start_date'] = dateFormatter.format(startDate);
      queryParameters['end_date'] = dateFormatter.format(endDate);
      final response = await ApiClient.get(
        '/api/v1/products/sales',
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
      ApiClient.logError(e, s);
      errorSnackBar('حدث خطأ أثناء جلب بيانات المبيعات. حاول مرة أخرى.');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  String formatCurrency(num amount) {
    return numberFormatter.format(amount);
  }

  num calculateAveragePrice(ProductSaleModel product) {
    if (product.totalQuantity == 0) return 0;
    return product.totalSales / product.totalQuantity;
  }

  Widget _buildDateSelector(String label, DateTime selectedDate) {
    return Expanded(
      child: GestureDetector(
        onTap: () async {
          final picked = await showAppDatePicker(
            context,
            initDate: selectedDate,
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

  void _sortByQuantity() {
    setState(() {
      sortedBy = 'quantity';
      isSortedByQuantityAsc = !isSortedByQuantityAsc;
      productSalesSummaries!.productsSales.sort((a, b) => isSortedByQuantityAsc
          ? a.totalQuantity.compareTo(b.totalQuantity)
          : b.totalQuantity.compareTo(a.totalQuantity));
    });
  }

  void _sortByTotal() {
    setState(() {
      sortedBy = 'total';
      isSortedByTotalAsc = !isSortedByTotalAsc;
      productSalesSummaries!.productsSales.sort((a, b) => isSortedByTotalAsc
          ? a.totalSales.compareTo(b.totalSales)
          : b.totalSales.compareTo(a.totalSales));
    });
  }

  void _sortByAvgPrice() {
    setState(() {
      sortedBy = 'average';
      isSortedByAvgPriceAsc = !isSortedByAvgPriceAsc;
      productSalesSummaries!.productsSales.sort((a, b) {
        final avgA = calculateAveragePrice(a);
        final avgB = calculateAveragePrice(b);
        return isSortedByAvgPriceAsc
            ? avgA.compareTo(avgB)
            : avgB.compareTo(avgA);
      });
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
              : SingleChildScrollView(
                  // Wrap the Column with SingleChildScrollView
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: Sizes.height_16),
                      Row(
                        children: [
                          _buildDateSelector('من', startDate),
                          SizedBox(width: Sizes.width_12),
                          _buildDateSelector('إلى', endDate),
                        ],
                      ),
                      SizedBox(height: Sizes.height_16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 20,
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
                                onTap: _sortByQuantity,
                                child: Row(
                                  children: [
                                    Text(
                                      'الكمية',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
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
                                onTap: _sortByAvgPrice,
                                child: Row(
                                  children: [
                                    Text(
                                      'متوسط السعر',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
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
                                onTap: _sortByTotal,
                                child: Row(
                                  children: [
                                    Text(
                                      'المجموع',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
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
                          ],
                          rows: productSalesSummaries!.productsSales
                              .asMap()
                              .entries
                              .map((entry) {
                            final ProductSaleModel summary = entry.value;
                            final avgPrice = calculateAveragePrice(summary);

                            return DataRow(
                              color: WidgetStateProperty.resolveWith<Color?>(
                                (Set<WidgetState> states) {
                                  if (entry.key.isEven)
                                    return Colors.grey.withAlpha(60);
                                  return null; // Use default value for other states and odd rows.
                                },
                              ),
                              cells: [
                                DataCell(
                                  GestureDetector(
                                    onTap: () {
                                      context.push(
                                        '/product/${summary.productId}/sales-report',
                                        extra: summary.name,
                                      );
                                    },
                                    child: SizedBox(
                                      width: 0.35 *
                                          MediaQuery.of(context).size.width,
                                      child: Text(
                                        summary.name,
                                      ),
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
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
