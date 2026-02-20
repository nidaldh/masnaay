import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/sales/layouts/products_sales_report_desktop.dart';
import 'package:mahaly/screens/sales/layouts/products_sales_report_mobile.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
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

  num calculateAveragePrice(ProductSaleModel product) {
    if (product.totalQuantity == 0) return 0;
    return product.totalSales / product.totalQuantity;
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

  void _onStartDateChanged(DateTime date) {
    setState(() {
      startDate = date;
    });
    fetchProductSalesSummaries();
  }

  void _onEndDateChanged(DateTime date) {
    setState(() {
      endDate = date;
    });
    fetchProductSalesSummaries();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'تقرير مبيعات المنتجات',
      body: ResponsiveUtils.isLargeScreen(context)
          ? ProductsSalesReportDesktopLayout(
              isLoading: isLoading,
              productSalesSummaries: productSalesSummaries,
              startDate: startDate,
              endDate: endDate,
              sortedBy: sortedBy,
              isSortedByQuantityAsc: isSortedByQuantityAsc,
              isSortedByTotalAsc: isSortedByTotalAsc,
              isSortedByAvgPriceAsc: isSortedByAvgPriceAsc,
              onStartDateChanged: _onStartDateChanged,
              onEndDateChanged: _onEndDateChanged,
              onSortByQuantity: _sortByQuantity,
              onSortByTotal: _sortByTotal,
              onSortByAvgPrice: _sortByAvgPrice,
              calculateAveragePrice: calculateAveragePrice,
              formatCurrency: formatCurrency,
            )
          : ProductsSalesReportMobileLayout(
              isLoading: isLoading,
              productSalesSummaries: productSalesSummaries,
              startDate: startDate,
              endDate: endDate,
              sortedBy: sortedBy,
              isSortedByQuantityAsc: isSortedByQuantityAsc,
              isSortedByTotalAsc: isSortedByTotalAsc,
              isSortedByAvgPriceAsc: isSortedByAvgPriceAsc,
              onStartDateChanged: _onStartDateChanged,
              onEndDateChanged: _onEndDateChanged,
              onSortByQuantity: _sortByQuantity,
              onSortByTotal: _sortByTotal,
              onSortByAvgPrice: _sortByAvgPrice,
              calculateAveragePrice: calculateAveragePrice,
              formatCurrency: formatCurrency,
            ),
    );
  }
}
