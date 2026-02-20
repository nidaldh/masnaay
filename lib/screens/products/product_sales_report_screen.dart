import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/sliver_app_bar_delegate.dart';
import 'package:mahaly/utils/sizes.dart';

class ProductSalesReportScreen extends StatefulWidget {
  final dynamic productId;
  final String? productName;

  const ProductSalesReportScreen({
    super.key,
    required this.productId,
    this.productName,
  });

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
      queryParameters['start_date'] = dateFormatter.format(startDate);
      queryParameters['end_date'] = dateFormatter.format(endDate);
      final response = await ApiClient.get(
        '/api/v1/products/${widget.productId}/sales',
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
            fetchProductSales();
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
              : Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.productName != null) ...[
                        Text(
                          widget.productName!.toString(),
                          style: TextStyle(
                            fontSize: Sizes.textSize_18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(
                          height: Sizes.height_16,
                        )
                      ],
                      Row(
                        children: [
                          _buildDateSelector('من', startDate),
                          SizedBox(width: Sizes.width_12),
                          _buildDateSelector('إلى', endDate),
                        ],
                      ),
                      _buildSummarySection(),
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
                                        bottom: BorderSide(
                                            color: Colors.grey[300]!),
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
}
