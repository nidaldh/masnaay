import 'package:flutter/material.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/screens/reports/base_sales_report_screen.dart';

class SalesReportScreen extends StatelessWidget {
  const SalesReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SalesReportProvider(),
      child: BaseSalesReportScreen(),
    );
  }
}
