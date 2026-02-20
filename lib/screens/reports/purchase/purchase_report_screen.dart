import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/controllers/purchase_report_provider.dart';
import 'package:mahaly/models/purchase_order_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/reports/purchase/layouts/purchase_report_desktop_layout.dart';
import 'package:mahaly/screens/reports/purchase/layouts/purchase_report_mobile_layout.dart';
import 'package:mahaly/utils/responsive/responsive_layout.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/const/router.dart';

class PurchaseReportScreen extends StatefulWidget {
  const PurchaseReportScreen({super.key});

  @override
  PurchaseReportScreenState createState() => PurchaseReportScreenState();
}

class PurchaseReportScreenState extends State<PurchaseReportScreen> {
  @override
  void initState() {
    super.initState();
  }

  String formatCurrency(num amount) {
    return numberFormatter.format(amount);
  }

  void _onPurchaseTap(PurchasesListItemModel purchase) {
    navigateTo('/vendor/${purchase.contactId}/purchase/${purchase.id}');
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PurchaseReportProvider()..fetchPurchases(),
      child: Consumer<PurchaseReportProvider>(
        builder: (context, provider, child) {
          void onStartDateChanged(DateTime date) {
            context.read<PurchaseReportProvider>().startDate = date;
          }

          void onEndDateChanged(DateTime date) {
            context.read<PurchaseReportProvider>().endDate = date;
          }

          void onApplyFilter() {
            context.read<PurchaseReportProvider>().fetchPurchases();
          }

          void onPageChanged(int page) {
            if (page > context.read<PurchaseReportProvider>().currentPage) {
              context.read<PurchaseReportProvider>().nextPage();
            } else if (page <
                context.read<PurchaseReportProvider>().currentPage) {
              context.read<PurchaseReportProvider>().prevPage();
            }
          }

          void onRowsPerPageChanged(int value) {
            context.read<PurchaseReportProvider>().setRowsPerPage(value);
            context.read<PurchaseReportProvider>().fetchPurchases();
          }

          return BaseScreen(
            title: 'purchaseReport'.tr(),
            paddingTop: true,
            body: ResponsiveLayout(
              mobileBody: PurchaseReportMobileLayout(
                isLoading: provider.isLoading,
                purchases: provider.paginatedPurchases,
                totalPurchases: provider.totalPurchases.toDouble(),
                purchasesCount: provider.filteredPurchases.length,
                startDate: provider.startDate ?? DateTime.now(),
                endDate: provider.endDate ?? DateTime.now(),
                currentPage: provider.currentPage,
                totalPages: provider.totalPages,
                rowsPerPage: provider.rowsPerPage,
                onStartDateChanged: onStartDateChanged,
                onEndDateChanged: onEndDateChanged,
                onApplyFilter: onApplyFilter,
                onPageChanged: onPageChanged,
                onRowsPerPageChanged: onRowsPerPageChanged,
                formatCurrency: formatCurrency,
                onPurchaseTap: _onPurchaseTap,
                allPurchases: provider.filteredPurchases,
              ),
              desktopBody: PurchaseReportDesktopLayout(
                isLoading: provider.isLoading,
                purchases: provider.paginatedPurchases,
                totalPurchases: provider.totalPurchases.toDouble(),
                purchasesCount: provider.filteredPurchases.length,
                startDate: provider.startDate ?? DateTime.now(),
                endDate: provider.endDate ?? DateTime.now(),
                currentPage: provider.currentPage,
                totalPages: provider.totalPages,
                rowsPerPage: provider.rowsPerPage,
                onStartDateChanged: onStartDateChanged,
                onEndDateChanged: onEndDateChanged,
                onApplyFilter: onApplyFilter,
                onPageChanged: onPageChanged,
                onRowsPerPageChanged: onRowsPerPageChanged,
                formatCurrency: formatCurrency,
                onPurchaseTap: _onPurchaseTap,
                allPurchases: provider.filteredPurchases,
              ),
            ),
          );
        },
      ),
    );
  }
}
