import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class DateDropdowns extends StatefulWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateChanged;
  final String? title;

  /// How many years in the past to show in the year dropdown
  final int yearsInPast;

  /// How many years in the future to show in the year dropdown
  final int yearsInFuture;

  const DateDropdowns({
    super.key,
    this.selectedDate,
    required this.onDateChanged,
    this.title,
    this.yearsInPast = 3,
    this.yearsInFuture = 2,
  });

  static int daysInMonth(int? year, int? month) {
    if (year == null || month == null) return 31;
    return DateTime(year, month + 1, 0).day;
  }

  @override
  State<DateDropdowns> createState() => _DateDropdownsState();
}

class _DateDropdownsState extends State<DateDropdowns> {
  /// Validates if the given date is not in the future (when yearsInFuture == 0)
  bool _isValidDate(DateTime date) {
    // If yearsInFuture is 0, don't allow future dates
    if (widget.yearsInFuture == 0) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final selectedDate = DateTime(date.year, date.month, date.day);
      return !selectedDate.isAfter(today);
    }
    return true;
  }

  /// Checks if current selected date is invalid (future date when not allowed)
  bool _hasInvalidDate() {
    if (widget.selectedDate == null) return false;
    return !_isValidDate(widget.selectedDate!);
  }

  @override
  Widget build(BuildContext context) {
    final int? displayDay = widget.selectedDate?.day;
    final int? displayMonth = widget.selectedDate?.month;
    final int? displayYear = widget.selectedDate?.year;

    // Create year range from past to future
    final currentYear = DateTime.now().year;
    final startYear = currentYear - widget.yearsInPast;
    final endYear = currentYear + widget.yearsInFuture;
    final yearRange = List.generate(
      endYear - startYear + 1,
      (index) => startYear + index,
    );

    final OutlineInputBorder blueEnabledBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Sizes.radius_10),
      borderSide: const BorderSide(color: Colors.blue, width: 1.0),
    );

    final OutlineInputBorder blueFocusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Sizes.radius_10),
      borderSide: const BorderSide(color: Colors.blue, width: 2.0),
    );

    // Reusable InputDecoration for day/month/year fields
    InputDecoration fieldDecoration(String label) => InputDecoration(
          labelText: label,
          // The main border around the field
          enabledBorder: blueEnabledBorder,
          // Border when the field is focused
          focusedBorder: blueFocusedBorder,
          // Reduce padding to make the field more compact
          isDense: true,
          labelStyle: Theme.of(context).textTheme.bodySmall,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              widget.title!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
        // Fixed width row with spacing between items
        IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min, // Added to allow shrinking
            children: [
              // Day dropdown - smaller width than others
              Flexible(
                // Changed from Expanded
                flex: 2, // Day gets less space
                fit: FlexFit.loose, // Added to allow child to be smaller
                child: DropdownButtonFormField<int>(
                  decoration: fieldDecoration('day'.tr()),
                  initialValue: displayDay,
                  // Prevents overflow
                  icon: Icon(Icons.arrow_drop_down, size: Sizes.iconSize_20),
                  items: List.generate(
                    DateDropdowns.daysInMonth(displayYear, displayMonth),
                    (index) => index + 1,
                  )
                      .map(
                        (day) => DropdownMenuItem<int>(
                          value: day,
                          child: Text(
                            day.toString(),
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (int? newDay) {
                    if (newDay == null) {
                      widget.onDateChanged(null);
                      return;
                    }
                    final int yearToUse = displayYear ?? DateTime.now().year;
                    final int monthToUse = displayMonth ?? DateTime.now().month;
                    final DateTime newDate =
                        DateTime(yearToUse, monthToUse, newDay);
                    widget.onDateChanged(newDate);
                    setState(() {});
                  },
                  validator: (value) {
                    if (value == null) return 'dayRequired'.tr();
                    return null;
                  },
                ),
              ),
              SizedBox(width: Sizes.width_4),
              // Month dropdown
              Flexible(
                // Changed from Expanded
                flex: 2, // Month gets less space
                fit: FlexFit.loose, // Added to allow child to be smaller
                child: DropdownButtonFormField<int>(
                  decoration: fieldDecoration('month'.tr()),
                  initialValue: displayMonth,
                  // Prevents overflow
                  icon: Icon(Icons.arrow_drop_down, size: Sizes.iconSize_20),
                  items: List.generate(12, (index) => index + 1)
                      .map(
                        (month) => DropdownMenuItem<int>(
                          value: month,
                          child: Text(
                            month.toString(),
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (int? newMonth) {
                    if (newMonth == null) {
                      widget.onDateChanged(null);
                      return;
                    }
                    final int yearToUse = displayYear ?? DateTime.now().year;
                    int dayToUse = displayDay ?? 1;

                    final int maxDaysInNewMonth =
                        DateDropdowns.daysInMonth(yearToUse, newMonth);
                    if (dayToUse > maxDaysInNewMonth) {
                      dayToUse = maxDaysInNewMonth;
                    }
                    final DateTime newDate =
                        DateTime(yearToUse, newMonth, dayToUse);
                    widget.onDateChanged(newDate);
                    setState(() {});
                  },
                  validator: (value) {
                    if (value == null) return 'monthRequired'.tr();
                    return null;
                  },
                ),
              ),
              SizedBox(width: Sizes.width_4),
              // Year dropdown - more space for 4 digits
              Flexible(
                // Changed from Expanded
                flex: 3, // Year gets more space for 4 digits
                fit: FlexFit.loose, // Added to allow child to be smaller
                child: DropdownButtonFormField<int>(
                  decoration: fieldDecoration('year'.tr()),
                  initialValue: displayYear,
                  // Prevents overflow
                  icon: Icon(Icons.arrow_drop_down, size: Sizes.iconSize_20),
                  items: yearRange
                      .map(
                        (year) => DropdownMenuItem<int>(
                          value: year,
                          child: Text(
                            year.toString(),
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (int? newYear) {
                    if (newYear == null) {
                      widget.onDateChanged(null);
                      return;
                    }
                    final int monthToUse = displayMonth ?? DateTime.now().month;
                    int dayToUse = displayDay ?? 1;

                    final int maxDaysInMonthForNewYear =
                        DateDropdowns.daysInMonth(newYear, monthToUse);
                    if (dayToUse > maxDaysInMonthForNewYear) {
                      dayToUse = maxDaysInMonthForNewYear;
                    }
                    final DateTime newDate =
                        DateTime(newYear, monthToUse, dayToUse);
                    widget.onDateChanged(newDate);
                    setState(() {});
                  },
                  validator: (value) {
                    if (value == null) return 'yearRequired'.tr();
                    return null;
                  },
                ),
              ),
            ],
          ),
        ),
        // Error text for invalid dates
        if (_hasInvalidDate()) ...[
          SizedBox(height: Sizes.height_8),
          Text(
            'futureDateNotAllowed'.tr(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }
}
