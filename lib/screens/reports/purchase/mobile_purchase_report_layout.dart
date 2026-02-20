import 'package:flutter/material.dart';
import 'package:mahaly/controllers/purchase_report_provider.dart';
import 'package:mahaly/screens/reports/purchase/base_purchase_report_utils.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/purchase_report/summary_card.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/widgets/common/date_preset_row.dart';

class MobilePurchaseReportLayout extends StatefulWidget {
  final PurchaseReportProvider provider;

  const MobilePurchaseReportLayout({super.key, required this.provider});

  @override
  State<MobilePurchaseReportLayout> createState() =>
      _MobilePurchaseReportLayoutState();
}

class _MobilePurchaseReportLayoutState
    extends State<MobilePurchaseReportLayout> {
  final ScrollController _scrollController = ScrollController();
  bool _isHeaderVisible = true;
  late DateTime stagedStartDate;
  late DateTime stagedEndDate;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    stagedStartDate = widget.provider.startDate ?? DateTime.now();
    stagedEndDate = widget.provider.endDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.offset > 50 && _isHeaderVisible) {
      setState(() {
        _isHeaderVisible = false;
      });
    } else if (_scrollController.offset <= 50 && !_isHeaderVisible) {
      setState(() {
        _isHeaderVisible = true;
      });
    }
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
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: _isHeaderVisible ? null : 0,
          child: Column(
            children: [
              PurchaseReportSummaryWidget(
                totalPurchases: provider.totalPurchases,
                purchasesCount: provider.filteredPurchases.length,
              ),
              Column(
                children: [
                  Column(
                    children: [
                      DateDropdowns(
                        title: 'startDate'.tr(),
                        selectedDate: stagedStartDate,
                        onDateChanged: _updateStartDate,
                      ),
                      SizedBox(height: Sizes.height_8),
                      DateDropdowns(
                        title: 'endDate'.tr(),
                        selectedDate: stagedEndDate,
                        onDateChanged: _updateEndDate,
                      ),
                    ],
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
                  SizedBox(height: Sizes.height_8),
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
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.zero,
            children: [
              provider.isLoading
                  ? BasePurchaseReportUtils.buildLoadingState(context)
                  : provider.errorMessage.isNotEmpty
                      ? BasePurchaseReportUtils.buildErrorState(
                          context, provider)
                      : provider.filteredPurchases.isEmpty
                          ? BasePurchaseReportUtils.buildEmptyState(context)
                          : Column(
                              children:
                                  provider.paginatedPurchases.map((purchase) {
                                return Card(
                                  margin: EdgeInsets.symmetric(
                                      horizontal: Sizes.paddingAll_16,
                                      vertical: Sizes.paddingAll_8),
                                  child: ListTile(
                                    title: Text(
                                        '${'contact'.tr()}: ${purchase.contactName ?? 'N/A'}\n${dateFormatter.format(purchase.date)}'),
                                    trailing: IconButton(
                                      icon: Icon(Icons.info_outline,
                                          color: theme.colorScheme.primary),
                                      tooltip: 'viewPurchaseInfo'.tr(),
                                      onPressed: () {
                                        navigateTo(
                                            '/vendor/${purchase.contactId}/purchase/${purchase.id}');
                                      },
                                    ),
                                    onTap: null,
                                    selected: false,
                                  ),
                                );
                              }).toList(),
                            ),
              if (provider.totalPages > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(Icons.chevron_left),
                      onPressed:
                          provider.currentPage > 0 ? provider.prevPage : null,
                    ),
                    Text(
                        '${provider.currentPage + 1} / ${provider.totalPages}'),
                    IconButton(
                      icon: Icon(Icons.chevron_right),
                      onPressed: provider.currentPage < provider.totalPages - 1
                          ? provider.nextPage
                          : null,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
