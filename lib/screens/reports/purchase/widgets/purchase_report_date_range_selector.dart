import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/common/date_preset_row.dart';

class PurchaseReportDateRangeSelector extends StatefulWidget {
  final DateTime startDate;
  final DateTime endDate;
  final Function(DateTime) onStartDateChanged;
  final Function(DateTime) onEndDateChanged;
  final VoidCallback onApplyFilter;
  final bool isDesktop;

  const PurchaseReportDateRangeSelector({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onApplyFilter,
    this.isDesktop = false,
  });

  @override
  State<PurchaseReportDateRangeSelector> createState() =>
      _PurchaseReportDateRangeSelectorState();
}

class _PurchaseReportDateRangeSelectorState
    extends State<PurchaseReportDateRangeSelector> {
  late DateTime _stagedStartDate;
  late DateTime _stagedEndDate;

  @override
  void initState() {
    super.initState();
    _stagedStartDate = widget.startDate;
    _stagedEndDate = widget.endDate;
  }

  @override
  void didUpdateWidget(covariant PurchaseReportDateRangeSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startDate != oldWidget.startDate) {
      setState(() {
        _stagedStartDate = widget.startDate;
      });
    }
    if (widget.endDate != oldWidget.endDate) {
      setState(() {
        _stagedEndDate = widget.endDate;
      });
    }
  }

  void _updateStartDate(DateTime? date) {
    if (date != null) {
      setState(() {
        _stagedStartDate = date;
      });
    }
  }

  void _updateEndDate(DateTime? date) {
    if (date != null) {
      setState(() {
        _stagedEndDate = date;
      });
    }
  }

  void _applyDateFilter() {
    if (_stagedStartDate.isAfter(_stagedEndDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('startDateMustBeBeforeEndDate'.tr())),
      );
      return;
    }
    widget.onStartDateChanged(_stagedStartDate);
    widget.onEndDateChanged(_stagedEndDate);
    widget.onApplyFilter();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool dateError = _stagedStartDate.isAfter(_stagedEndDate);

    if (widget.isDesktop) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'reportRange'.tr(),
                style: theme.textTheme.titleMedium,
              ),
              SizedBox(height: Sizes.height_16),
              DateDropdowns(
                title: 'startDate'.tr(),
                selectedDate: _stagedStartDate,
                onDateChanged: _updateStartDate,
              ),
              SizedBox(height: Sizes.height_8),
              DateDropdowns(
                title: 'endDate'.tr(),
                selectedDate: _stagedEndDate,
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
              SizedBox(height: Sizes.height_16),
              DatePresetRow(
                onDateRangeSelected: (range) {
                  setState(() {
                    _stagedStartDate = range.start;
                    _stagedEndDate = range.end;
                  });
                  _applyDateFilter();
                },
                enabled: !dateError,
                showLast90Days: true,
                showThisYear: true,
              ),
              SizedBox(height: Sizes.height_16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: dateError ? null : _applyDateFilter,
                  icon: const Icon(Icons.filter_alt),
                  label: Text('applyFilter'.tr()),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: Sizes.height_12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Mobile layout
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DateDropdowns(
          title: 'startDate'.tr(),
          selectedDate: _stagedStartDate,
          onDateChanged: _updateStartDate,
        ),
        SizedBox(height: Sizes.height_8),
        DateDropdowns(
          title: 'endDate'.tr(),
          selectedDate: _stagedEndDate,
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
        SizedBox(height: Sizes.height_8),
        DatePresetRow(
          onDateRangeSelected: (range) {
            setState(() {
              _stagedStartDate = range.start;
              _stagedEndDate = range.end;
            });
            _applyDateFilter();
          },
          enabled: !dateError,
        ),
        SizedBox(height: Sizes.height_12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: dateError ? null : _applyDateFilter,
            icon: const Icon(Icons.filter_alt),
            label: Text('applyFilter'.tr()),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.height_12),
            ),
          ),
        ),
      ],
    );
  }
}
