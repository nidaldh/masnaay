import 'package:flutter/material.dart';
import 'package:mahaly/controllers/purchase_report_provider.dart';
import 'package:mahaly/screens/reports/base_purchase_report_utils.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/purchase_report/summary_card.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:mahaly/const/router.dart';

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
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: _isHeaderVisible ? null : 0,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: PurchaseReportSummaryCard(
                  totalPurchases: provider.totalPurchases,
                  purchasesCount: provider.filteredPurchases.length,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DateDropdowns(
                            title: 'start_date'.tr(),
                            selectedDate: stagedStartDate,
                            onDateChanged: _updateStartDate,
                          ),
                        ),
                        SizedBox(width: Sizes.width_8),
                        Expanded(
                          child: DateDropdowns(
                            title: 'end_date'.tr(),
                            selectedDate: stagedEndDate,
                            onDateChanged: _updateEndDate,
                          ),
                        ),
                      ],
                    ),
                    if (dateError)
                      Padding(
                        padding: EdgeInsets.only(top: Sizes.height_8),
                        child: Text(
                          'start_date_must_be_before_end_date'.tr(),
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.error),
                        ),
                      ),
                    SizedBox(height: Sizes.height_8),
                    Wrap(
                      spacing: Sizes.width_8,
                      runSpacing: Sizes.height_8,
                      children: [
                        ElevatedButton(
                          onPressed: _presetToday,
                          child: Text('purchase_date_preset_today'.tr()),
                        ),
                        ElevatedButton(
                          onPressed: _presetThisWeek,
                          child: Text('purchase_date_preset_this_week'.tr()),
                        ),
                        ElevatedButton(
                          onPressed: _presetThisMonth,
                          child: Text('purchase_date_preset_this_month'.tr()),
                        ),
                        ElevatedButton(
                          onPressed: _presetLast30Days,
                          child: Text('purchase_date_preset_last_30_days'.tr()),
                        ),
                        ElevatedButton(
                          onPressed: dateError ? null : _applyDateFilter,
                          child: Text('apply_filter'.tr()),
                        ),
                      ],
                    ),
                    SizedBox(height: Sizes.height_8),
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
                  ],
                ),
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
                                      tooltip: 'view_purchase_info'.tr(),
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
              // Pagination controls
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

  final int _currentPage = 0;

  Widget _buildDatePresetButton(
      BuildContext context, String label, VoidCallback onTap) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(left: Sizes.paddingAll_8),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          foregroundColor: theme.colorScheme.onSurfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.paddingAll_12,
            vertical: Sizes.paddingAll_8,
          ),
          elevation: 0,
        ),
        child: Text(label, style: theme.textTheme.labelLarge),
      ),
    );
  }
}
