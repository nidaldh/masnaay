import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/common/date_preset_row.dart';
import 'package:easy_localization/easy_localization.dart';

class DateRangeFilterSection extends StatefulWidget {
  final DateTimeRange? selectedDateRange;
  final Function(DateTimeRange?) onDateRangeChanged;

  const DateRangeFilterSection({
    super.key,
    required this.selectedDateRange,
    required this.onDateRangeChanged,
  });

  @override
  _DateRangeFilterSectionState createState() => _DateRangeFilterSectionState();
}

class _DateRangeFilterSectionState extends State<DateRangeFilterSection> {
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _startDate = widget.selectedDateRange?.start;
    _endDate = widget.selectedDateRange?.end;
  }

  @override
  void didUpdateWidget(covariant DateRangeFilterSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDateRange != oldWidget.selectedDateRange) {
      _startDate = widget.selectedDateRange?.start;
      _endDate = widget.selectedDateRange?.end;
    }
  }

  void _updateDateRange() {
    if (_startDate != null && _endDate != null) {
      widget.onDateRangeChanged(
          DateTimeRange(start: _startDate!, end: _endDate!));
    } else {
      widget.onDateRangeChanged(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Custom Date Range (Date Dropdowns)
        _buildSectionTitle(context, 'customDateRange'.tr()),
        SizedBox(height: Sizes.height_12),
        DateDropdowns(
          title: 'startDate'.tr(),
          selectedDate: _startDate,
          onDateChanged: (date) {
            setState(() {
              _startDate = date;
            });
            _updateDateRange();
          },
          yearsInFuture: 0,
        ),
        SizedBox(height: Sizes.height_12),
        DateDropdowns(
          title: 'endDate'.tr(),
          selectedDate: _endDate,
          onDateChanged: (date) {
            setState(() {
              _endDate = date;
            });
            _updateDateRange();
          },
          yearsInFuture: 0,
        ),
        SizedBox(height: Sizes.height_24),

        DatePresetRow(
          onDateRangeSelected: (range) {
            setState(() {
              _startDate = range.start;
              _endDate = range.end;
            });
            widget.onDateRangeChanged(range);
          },
          showThisYear: true,
          showLast90Days: true,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
