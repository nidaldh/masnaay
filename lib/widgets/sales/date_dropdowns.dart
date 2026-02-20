import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class DateDropdowns extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final int? displayDay = selectedDate?.day;
    final int? displayMonth = selectedDate?.month;
    final int? displayYear = selectedDate?.year;

    // Create year range from past to future
    final currentYear = DateTime.now().year;
    final startYear = currentYear - yearsInPast;
    final endYear = currentYear + yearsInFuture;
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
          focusedBorder: blueFocusedBorder,
          errorBorder: blueEnabledBorder.copyWith(
            borderSide: const BorderSide(color: Colors.red, width: 1.0),
          ),
          focusedErrorBorder: blueFocusedBorder.copyWith(
            borderSide: const BorderSide(color: Colors.red, width: 2.0),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: Sizes.paddingAll_8,
            vertical: Sizes.paddingAll_10,
          ),
          // Ensure label doesn't take too much space
          isDense: true,
          labelStyle: theme.textTheme.bodySmall,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.primaryColorDark,
            ),
          ),
          SizedBox(height: Sizes.height_4),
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
                  decoration: fieldDecoration('اليوم'),
                  // Prevents overflow
                  icon: Icon(Icons.arrow_drop_down, size: Sizes.iconSize_20),
                  items: List.generate(
                    daysInMonth(displayYear, displayMonth),
                    (index) => index + 1,
                  )
                      .map(
                        (day) => DropdownMenuItem<int>(
                          value: day,
                          child: Text(
                            day.toString(),
                            style: theme.textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  value: displayDay,
                  onChanged: (int? newDay) {
                    if (newDay == null) {
                      onDateChanged(null);
                      return;
                    }
                    final int yearToUse = displayYear ?? DateTime.now().year;
                    final int monthToUse = displayMonth ?? DateTime.now().month;
                    onDateChanged(DateTime(yearToUse, monthToUse, newDay));
                  },
                  validator: (value) {
                    if (value == null) return 'الرجاء اختيار اليوم';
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
                  decoration: fieldDecoration('الشهر'),
                  // Prevents overflow
                  icon: Icon(Icons.arrow_drop_down, size: Sizes.iconSize_20),
                  items: List.generate(12, (index) => index + 1)
                      .map(
                        (month) => DropdownMenuItem<int>(
                          value: month,
                          child: Text(
                            month.toString(),
                            style: theme.textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  value: displayMonth,
                  onChanged: (int? newMonth) {
                    if (newMonth == null) {
                      onDateChanged(null);
                      return;
                    }
                    final int yearToUse = displayYear ?? DateTime.now().year;
                    int dayToUse = displayDay ?? 1;

                    final int maxDaysInNewMonth =
                        daysInMonth(yearToUse, newMonth);
                    if (dayToUse > maxDaysInNewMonth) {
                      dayToUse = maxDaysInNewMonth;
                    }
                    onDateChanged(DateTime(yearToUse, newMonth, dayToUse));
                  },
                  validator: (value) {
                    if (value == null) return 'الرجاء اختيار الشهر';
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
                  decoration: fieldDecoration('السنة'),
                  // Prevents overflow
                  icon: Icon(Icons.arrow_drop_down, size: Sizes.iconSize_20),
                  items: yearRange
                      .map(
                        (year) => DropdownMenuItem<int>(
                          value: year,
                          child: Text(
                            year.toString(),
                            style: theme.textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  value: displayYear,
                  onChanged: (int? newYear) {
                    if (newYear == null) {
                      onDateChanged(null);
                      return;
                    }
                    final int monthToUse = displayMonth ?? DateTime.now().month;
                    int dayToUse = displayDay ?? 1;

                    final int maxDaysInMonthForNewYear =
                        daysInMonth(newYear, monthToUse);
                    if (dayToUse > maxDaysInMonthForNewYear) {
                      dayToUse = maxDaysInMonthForNewYear;
                    }
                    onDateChanged(DateTime(newYear, monthToUse, dayToUse));
                  },
                  validator: (value) {
                    if (value == null) return 'الرجاء اختيار السنة';
                    return null;
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
