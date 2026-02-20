import 'package:flutter/material.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/widgets/sales_report/summary_card.dart';
import 'package:mahaly/screens/reports/sales_report/utils/sales_report_utils.dart';
import 'package:mahaly/models/order_model.dart';

/// Widget for displaying enhanced sales analytics and summary
class SalesAnalyticsPanel extends StatelessWidget {
  final SalesReportProvider provider;
  final List<OrderModel> orders;

  const SalesAnalyticsPanel({
    super.key,
    required this.provider,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    final summaryData = SalesReportUtils.calculateSalesSummary(orders);

    return SalesReportSummaryWidget(
      totalSales: summaryData['totalSales'],
      paidSales: summaryData['paidSales'],
      unpaidSales: summaryData['unpaidSales'],
      ordersCount: summaryData['ordersCount'],
    );
  }
}
