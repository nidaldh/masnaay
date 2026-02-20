import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/purchase_order_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/reports/purchase/widgets/purchase_report_summary_card.dart';
import 'package:mahaly/screens/reports/purchase/widgets/purchase_report_date_range_selector.dart';
import 'package:mahaly/screens/reports/purchase/widgets/purchase_report_data_table.dart';
import 'package:mahaly/screens/reports/purchase/widgets/purchase_report_pagination_wrapper.dart';

class PurchaseReportDesktopLayout extends StatelessWidget {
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

  const PurchaseReportDesktopLayout({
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
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left panel: Filters and summary
        Expanded(
          flex: 3,
          child: Column(
            children: [
              PurchaseReportSummaryCard(
                totalPurchases: totalPurchases,
                purchasesCount: purchasesCount,
                purchases: allPurchases,
                formatCurrency: formatCurrency,
              ),
              SizedBox(height: Sizes.height_16),
              PurchaseReportDateRangeSelector(
                startDate: startDate,
                endDate: endDate,
                onStartDateChanged: onStartDateChanged,
                onEndDateChanged: onEndDateChanged,
                onApplyFilter: onApplyFilter,
                isDesktop: true,
              ),
            ],
          ),
        ),
        SizedBox(width: Sizes.width_16),
        // Right panel: Data table
        Expanded(
          flex: 7,
          child: Card(
            margin: EdgeInsets.all(Sizes.paddingAll_16),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: purchases.isEmpty
                      ? _buildEmptyState(context)
                      : PurchaseReportDataTable(
                          purchases: purchases,
                          formatCurrency: formatCurrency,
                          onPurchaseTap: onPurchaseTap,
                        ),
                ),
                // Pagination controls
                if (totalPages > 1)
                  PurchaseReportPaginationWrapper(
                    currentPage: currentPage,
                    totalPages: totalPages,
                    totalItems: purchasesCount,
                    currentItemsCount: purchases.length,
                    rowsPerPage: rowsPerPage,
                    onPageChanged: onPageChanged,
                    onRowsPerPageChanged: onRowsPerPageChanged,
                  ),
              ],
            ),
          ),
        ),
      ],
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
