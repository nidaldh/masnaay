import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/products/layouts/product_sales_report_desktop.dart';
import 'package:mahaly/screens/products/layouts/product_sales_report_mobile.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/snack_bar.dart';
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
        errorSnackBar(
            context, 'فشل في استرجاع بيانات المبيعات'); // Added context
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      errorSnackBar(context,
          'حدث خطأ أثناء جلب بيانات المبيعات. حاول مرة أخرى.'); // Added context
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  String formatCurrency(num amount) {
    return numberFormatter.format(amount);
  }

  void _onStartDateChanged(DateTime date) {
    setState(() {
      startDate = date;
    });
    fetchProductSales();
  }

  void _onEndDateChanged(DateTime date) {
    setState(() {
      endDate = date;
    });
    fetchProductSales();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'تقرير مبيعات المنتج',
      body: ResponsiveUtils.isLargeScreen(context)
          ? ProductSalesReportDesktopLayout(
              isLoading: isLoading,
              productSales: productSales,
              startDate: startDate,
              endDate: endDate,
              productName: widget.productName,
              onStartDateChanged: _onStartDateChanged,
              onEndDateChanged: _onEndDateChanged,
              formatCurrency: formatCurrency,
            )
          : ProductSalesReportMobileLayout(
              isLoading: isLoading,
              productSales: productSales,
              startDate: startDate,
              endDate: endDate,
              productName: widget.productName,
              onStartDateChanged: _onStartDateChanged,
              onEndDateChanged: _onEndDateChanged,
              formatCurrency: formatCurrency,
            ),
    );
  }
}
