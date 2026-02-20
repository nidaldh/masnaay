import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/purchase_order_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/reports/purchase/widgets/purchase_report_summary_card.dart';
import 'package:mahaly/screens/reports/purchase/widgets/purchase_report_date_range_selector.dart';
import 'package:mahaly/screens/reports/purchase/widgets/purchase_report_list_item.dart';
import 'package:mahaly/screens/reports/purchase/widgets/purchase_report_pagination_wrapper.dart';

class PurchaseReportMobileLayout extends StatefulWidget {
  final bool isLoading;
  final List<PurchasesListItemModel> purchases;
  final double totalPurchases;
  final int purchasesCount;
  final DateTime startDate;
  final DateTime endDate;
  final int currentPage;
  final int totalPages;
  final int rowsPerPage;
  final Function(DateTime) onStartDateChanged;
  final Function(DateTime) onEndDateChanged;
  final VoidCallback onApplyFilter;
  final Function(int) onPageChanged;
  final Function(int) onRowsPerPageChanged;
  final Function(num) formatCurrency;
  final Function(PurchasesListItemModel) onPurchaseTap;
  final List<PurchasesListItemModel> allPurchases;

  const PurchaseReportMobileLayout({
    super.key,
    required this.isLoading,
    required this.purchases,
    required this.totalPurchases,
    required this.purchasesCount,
    required this.startDate,
    required this.endDate,
    required this.currentPage,
    required this.totalPages,
    required this.rowsPerPage,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onApplyFilter,
    required this.onPageChanged,
    required this.onRowsPerPageChanged,
    required this.formatCurrency,
    required this.onPurchaseTap,
    required this.allPurchases,
  });

  @override
  State<PurchaseReportMobileLayout> createState() =>
      _PurchaseReportMobileLayoutState();
}

class _PurchaseReportMobileLayoutState
    extends State<PurchaseReportMobileLayout> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          PurchaseReportSummaryCard(
            totalPurchases: widget.totalPurchases,
            purchasesCount: widget.purchasesCount,
            purchases: widget.allPurchases,
            formatCurrency: widget.formatCurrency,
          ),
          PurchaseReportDateRangeSelector(
            startDate: widget.startDate,
            endDate: widget.endDate,
            onStartDateChanged: widget.onStartDateChanged,
            onEndDateChanged: widget.onEndDateChanged,
            onApplyFilter: widget.onApplyFilter,
            isDesktop: false,
          ),
          ...widget.isLoading
              ? [_buildLoadingState(context)]
              : widget.purchases.isEmpty
                  ? [_buildEmptyState(context)]
                  : [
                      ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        children: widget.purchases
                            .map((purchase) => PurchaseReportListItem(
                                  purchase: purchase,
                                  onPurchaseTap: widget.onPurchaseTap,
                                ))
                            .toList(),
                      ),
                      if (widget.totalPages > 1)
                        PurchaseReportPaginationWrapper(
                          currentPage: widget.currentPage,
                          totalPages: widget.totalPages,
                          totalItems: widget.purchasesCount,
                          currentItemsCount: widget.purchases.length,
                          rowsPerPage: widget.rowsPerPage,
                          onPageChanged: widget.onPageChanged,
                          onRowsPerPageChanged: widget.onRowsPerPageChanged,
                        ),
                    ],
        ],
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          SizedBox(height: Sizes.height_16),
          Text('loadingData'.tr()),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long,
            size: Sizes.iconSize_40,
            color: Theme.of(context).colorScheme.onSurface.withAlpha(40),
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'noPurchasesInPeriod'.tr(),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(70),
            ),
          ),
        ],
      ),
    );
  }
}
