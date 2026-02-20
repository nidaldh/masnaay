import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/responsive/responsive_layout.dart';
import 'package:mahaly/screens/reports/sales_report/layouts/sales_report_desktop_layout.dart';
import 'package:mahaly/screens/reports/sales_report/layouts/sales_report_mobile_layout.dart';

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  _SalesReportScreenState createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SalesReportProvider()..fetchOrders(),
      child: Consumer<SalesReportProvider>(builder: (context, provider, _) {
        return BaseScreen(
          title: 'salesReportTitle'.tr(),
          paddingTop: true,
          body: ResponsiveLayout(
            mobileBody: SalesReportMobileLayout(provider: provider),
            desktopBody: SalesReportDesktopLayout(provider: provider),
          ),
        );
      }),
    );
  }
}
