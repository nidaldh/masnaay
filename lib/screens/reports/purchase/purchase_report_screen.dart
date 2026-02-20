import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mahaly/controllers/purchase_report_provider.dart';
import 'package:mahaly/screens/reports/purchase/base_purchase_report_screen.dart';

class PurchaseReportScreen extends StatelessWidget {
  const PurchaseReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PurchaseReportProvider(),
      child: const BasePurchaseReportScreen(),
    );
  }
}
