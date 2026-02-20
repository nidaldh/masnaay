import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';

/// Widget for selecting date range using dropdown selectors
class SalesDateRangeSelector extends StatelessWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final ValueChanged<DateTime?> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;

  const SalesDateRangeSelector({
    super.key,
    this.startDate,
    this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'selectDateRange'.tr(),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        SizedBox(height: Sizes.height_8),
        DateDropdowns(
          selectedDate: startDate,
          onDateChanged: onStartDateChanged,
          title: 'startDate'.tr(),
          yearsInPast: 5,
          yearsInFuture: 0, // Don't allow future dates
        ),
        SizedBox(width: Sizes.width_16),
        DateDropdowns(
          selectedDate: endDate,
          onDateChanged: onEndDateChanged,
          title: 'endDate'.tr(),
          yearsInPast: 5,
          yearsInFuture: 0, // Don't allow future dates
        ),
        if (_hasInvalidDateRange()) ...[
          SizedBox(height: Sizes.height_8),
          Text(
            'invalidDateRange'.tr(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }

  bool _hasInvalidDateRange() {
    if (startDate == null || endDate == null) return false;
    return startDate!.isAfter(endDate!);
  }
}
