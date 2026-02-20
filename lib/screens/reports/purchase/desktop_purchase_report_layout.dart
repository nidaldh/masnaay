import 'package:flutter/material.dart';
import 'package:mahaly/controllers/purchase_report_provider.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/purchase_report/summary_card.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';
import 'package:mahaly/widgets/common/date_preset_row.dart';

class DesktopPurchaseReportLayout extends StatefulWidget {
  final PurchaseReportProvider provider;

  const DesktopPurchaseReportLayout({super.key, required this.provider});

  @override
  State<DesktopPurchaseReportLayout> createState() =>
      _DesktopPurchaseReportLayoutState();
}

class _DesktopPurchaseReportLayoutState
    extends State<DesktopPurchaseReportLayout> {
  late DateTime stagedStartDate;
  late DateTime stagedEndDate;

  @override
  void initState() {
    super.initState();
    stagedStartDate = widget.provider.startDate ?? DateTime.now();
    stagedEndDate = widget.provider.endDate ?? DateTime.now();
  }

  void _updateStartDate(DateTime? date) {
    if (date != null) {
      setState(() {
        stagedStartDate = date;
      });
    }
  }

  void _updateEndDate(DateTime? date) {
    if (date != null) {
      setState(() {
        stagedEndDate = date;
      });
    }
  }

  void _applyDateFilter() {
    if (stagedStartDate.isAfter(stagedEndDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('startDateMustBeBeforeEndDate'.tr())),
      );
      return;
    }
    widget.provider.setDateRange(
        DateTimeRange(start: stagedStartDate, end: stagedEndDate));
    widget.provider.fetchPurchases();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = widget.provider;
    final bool dateError = stagedStartDate.isAfter(stagedEndDate);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left panel: Filters and summary
        Expanded(
          flex: 3,
          child: Card(
            margin: EdgeInsets.all(Sizes.paddingAll_16),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: Sizes.height_16,
                      children: [
                        Text('reportRange'.tr(),
                            style: theme.textTheme.titleMedium),
                        DateDropdowns(
                          title: 'startDate'.tr(),
                          selectedDate: stagedStartDate,
                          onDateChanged: _updateStartDate,
                        ),
                        DateDropdowns(
                          title: 'endDate'.tr(),
                          selectedDate: stagedEndDate,
                          onDateChanged: _updateEndDate,
                        ),
                        if (dateError)
                          Padding(
                            padding: EdgeInsets.only(top: Sizes.height_8),
                            child: Text(
                              'startDateMustBeBeforeEndDate'.tr(),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: theme.colorScheme.error),
                            ),
                          ),
                        DatePresetRow(
                          onDateRangeSelected: (range) {
                            setState(() {
                              stagedStartDate = range.start;
                              stagedEndDate = range.end;
                            });
                            _applyDateFilter();
                          },
                          enabled: !dateError,
                        ),
                      ],
                    ),
                    SizedBox(height: Sizes.height_16),
                    PurchaseReportSummaryWidget(
                      totalPurchases: widget.provider.totalPurchases,
                      purchasesCount: widget.provider.filteredPurchases.length,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Right panel: Data table
        Expanded(
          flex: 7,
          child: Card(
            margin: EdgeInsets.all(Sizes.paddingAll_16),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text('contact'.tr())),
                          DataColumn(label: Text('date'.tr())),
                          DataColumn(label: Text('total'.tr())),
                          DataColumn(label: Text('actions'.tr())),
                        ],
                        rows: provider.paginatedPurchases.map((purchase) {
                          return DataRow(
                            cells: [
                              DataCell(Text(
                                  purchase.contactName.toString() ?? 'N/A',
                                  style: theme.textTheme.bodyMedium)),
                              DataCell(Text(dateFormatter.format(purchase.date),
                                  style: theme.textTheme.bodyMedium)),
                              DataCell(Text(
                                  numberFormatter.format(purchase.total),
                                  style: theme.textTheme.bodyMedium)),
                              DataCell(
                                IconButton(
                                  icon: Icon(Icons.info_outline,
                                      color: theme.colorScheme.primary),
                                  tooltip: 'viewPurchaseInfo'.tr(),
                                  onPressed: () {
                                    navigateTo(
                                        '/vendor/${purchase.contactId}/purchase/${purchase.id}');
                                  },
                                ),
                              ),
                            ],
                            selected: false,
                            onSelectChanged: null,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  // Pagination controls
                  if (provider.totalPages > 1)
                    PaginationControls(
                      currentPage: provider.currentPage,
                      totalPages: provider.totalPages,
                      totalItems: provider.totalPurchases.toInt(),
                      currentItemsCount: provider.filteredPurchases.length,
                      onRowsPerPageChanged: (value) {
                        provider.setRowsPerPage(value);
                        provider.fetchPurchases();
                      },
                      onPageChanged: (page) {
                        if (page > provider.currentPage) {
                          provider.nextPage();
                        } else if (page < provider.currentPage) {
                          provider.prevPage();
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
