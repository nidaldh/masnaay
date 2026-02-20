import 'package:flutter/material.dart';
import 'package:mahaly/controllers/purchase_report_provider.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/purchase_report/summary_card.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';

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
        SnackBar(content: Text('start_date_must_be_before_end_date'.tr())),
      );
      return;
    }
    widget.provider.setDateRange(
        DateTimeRange(start: stagedStartDate, end: stagedEndDate));
    widget.provider.fetchPurchases();
  }

  void _presetToday() {
    final today = DateTime.now();
    setState(() {
      stagedStartDate = today;
      stagedEndDate = today;
    });
  }

  void _presetThisWeek() {
    final now = DateTime.now();
    final firstDayOfWeek =
        now.subtract(Duration(days: now.weekday - DateTime.saturday));
    setState(() {
      stagedStartDate = firstDayOfWeek;
      stagedEndDate = now;
    });
  }

  void _presetThisMonth() {
    final now = DateTime.now();
    setState(() {
      stagedStartDate = DateTime(now.year, now.month, 1);
      stagedEndDate = now;
    });
  }

  void _presetLast30Days() {
    final now = DateTime.now();
    setState(() {
      stagedStartDate = now.subtract(const Duration(days: 30));
      stagedEndDate = now;
    });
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
                    Row(
                      children: [
                        Icon(Icons.filter_list,
                            color: theme.colorScheme.primary,
                            size: Sizes.iconSize_24),
                        SizedBox(width: Sizes.width_8),
                        Text('filter'.tr(),
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: Sizes.height_16),
                    // Date range selectors
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Sizes.radius_8),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('report_range'.tr(),
                                style: theme.textTheme.titleMedium),
                            SizedBox(height: Sizes.height_8),
                            Column(
                              spacing: Sizes.height_8,
                              children: [
                                DateDropdowns(
                                  title: 'start_date'.tr(),
                                  selectedDate: stagedStartDate,
                                  onDateChanged: _updateStartDate,
                                ),
                                DateDropdowns(
                                  title: 'end_date'.tr(),
                                  selectedDate: stagedEndDate,
                                  onDateChanged: _updateEndDate,
                                ),
                              ],
                            ),
                            if (dateError)
                              Padding(
                                padding: EdgeInsets.only(top: Sizes.height_8),
                                child: Text(
                                  'start_date_must_be_before_end_date'.tr(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.error),
                                ),
                              ),
                            SizedBox(height: Sizes.height_8),
                            Wrap(
                              spacing: Sizes.width_8,
                              runSpacing: Sizes.height_8,
                              children: [
                                ElevatedButton(
                                  onPressed: _presetToday,
                                  child:
                                      Text('purchase_date_preset_today'.tr()),
                                ),
                                ElevatedButton(
                                  onPressed: _presetThisWeek,
                                  child: Text(
                                      'purchase_date_preset_this_week'.tr()),
                                ),
                                ElevatedButton(
                                  onPressed: _presetThisMonth,
                                  child: Text(
                                      'purchase_date_preset_this_month'.tr()),
                                ),
                                ElevatedButton(
                                  onPressed: _presetLast30Days,
                                  child: Text(
                                      'purchase_date_preset_last_30_days'.tr()),
                                ),
                                ElevatedButton(
                                  onPressed:
                                      dateError ? null : _applyDateFilter,
                                  child: Text('apply_filter'.tr()),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: Sizes.height_16),
                    // Search
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'purchase_search_hint'.tr(),
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: (value) {
                        // Implement search logic if needed
                      },
                    ),
                    SizedBox(height: Sizes.height_24),
                    PurchaseReportSummaryCard(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.receipt_long,
                          color: theme.colorScheme.primary,
                          size: Sizes.iconSize_24),
                      SizedBox(width: Sizes.width_8),
                      Text('purchase_report'.tr(),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      SizedBox(width: Sizes.width_8),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: Sizes.paddingAll_8,
                            vertical: Sizes.paddingAll_4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(Sizes.radius_16),
                        ),
                        child: Text(
                          '${widget.provider.filteredPurchases.length} ${'purchase_summary_count'.tr()}',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontSize: Sizes.textSize_12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Sizes.height_16),
                  Expanded(
                    child: Scrollbar(
                      thumbVisibility: true,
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
                                DataCell(Text(
                                    dateFormatter.format(purchase.date),
                                    style: theme.textTheme.bodyMedium)),
                                DataCell(Text(
                                    numberFormatter.format(purchase.total),
                                    style: theme.textTheme.bodyMedium)),
                                DataCell(
                                  IconButton(
                                    icon: Icon(Icons.info_outline,
                                        color: theme.colorScheme.primary),
                                    tooltip: 'view_purchase_info'.tr(),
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
                  ),
                  // Pagination controls
                  if (provider.totalPages > 1)
                    PaginationControls(
                      currentPage: provider.currentPage,
                      totalPages: provider.totalPages,
                      totalItems: provider.totalPurchases.toInt(),
                      currentItemsCount: provider.filteredPurchases.length,
                      onRowsPerPageChanged: (value){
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
