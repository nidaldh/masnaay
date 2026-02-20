import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/sliver_app_bar_delegate.dart';
import 'package:mahaly/utils/sizes.dart';

class ProductSalesReportScreen extends StatefulWidget {
  final dynamic productId;

  const ProductSalesReportScreen({super.key, required this.productId});

  @override
  _ProductSalesReportScreenState createState() =>
      _ProductSalesReportScreenState();
}

class _ProductSalesReportScreenState extends State<ProductSalesReportScreen> {
  bool isLoading = false;
  ProductSales? productSales;
  DateTime startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    fetchProductSales();
  }

  Future<void> fetchProductSales() async {
    setState(() {
      isLoading = true;
    });
    try {
      final queryParameters = <String, dynamic>{};
      queryParameters['start_date'] =
          dateFormatter.format(startDate);
      queryParameters['end_date'] = dateFormatter.format(endDate);
      final response = await ApiService().getRequest(
        '/api/products/${widget.productId}/sales',
        query: queryParameters,
      );
      if (response.statusCode == 200) {
        setState(() {
          productSales = ProductSales.fromJson(response.data);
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

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'تقرير مبيعات المنتج',
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : productSales == null
              ? Center(
                  child: Text(
                    'لا توجد بيانات مبيعات متاحة',
                    style: TextStyle(
                      fontSize: Sizes.textSize_16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              : Column(
                  children: [
                    _buildSummarySection(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildDateSelector('من', startDate),
                        _buildDateSelector('إلى', endDate),
                      ],
                    ),
                    Expanded(
                      child: CustomScrollView(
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
                          ),
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final sale = productSales!.sales[index];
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
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildSummarySection() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem(
              'إجمالي المبيعات', formatCurrency(productSales!.totalSales)),
          _buildSummaryItem(
              'إجمالي الكمية', productSales!.totalQuantity.toString()),
        ],
      ),
    );
  }

  Widget _buildDateSelector(
    String label,
    DateTime selectedDate,
  ) {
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
          fetchProductSales();
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.vertical_10,
        ),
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

  Widget _buildSummaryItem(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: Sizes.textSize_14,
            color: Colors.grey[700],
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
}
