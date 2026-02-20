import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class DateDropdowns extends StatelessWidget {
  final int? selectedDay;
  final int? selectedMonth;
  final int? selectedYear;
  final ValueChanged<int?> onDayChanged;
  final ValueChanged<int?> onMonthChanged;
  final ValueChanged<int?> onYearChanged;
  final String? title;

  const DateDropdowns({
    super.key,
    this.selectedDay,
    this.selectedMonth,
    this.selectedYear,
    required this.onDayChanged,
    required this.onMonthChanged,
    required this.onYearChanged,
    this.title,
  });

  static int daysInMonth(int? year, int? month) {
    if (year == null || month == null) return 31;
    return DateTime(year, month + 1, 0).day;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8, // Reduced horizontal padding
            vertical: 10, // Reduced vertical padding
          ),
          // Ensure label doesn't take too much space
          isDense: true,
          labelStyle: TextStyle(fontSize: Sizes.textSize_12),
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
            children: [
              // Day dropdown - smaller width than others
              Expanded(
                flex: 2, // Day gets less space
                child: DropdownButtonFormField<int>(
                  decoration: fieldDecoration('اليوم'),
                  isExpanded: true, // Prevents overflow
                  icon: const Icon(Icons.arrow_drop_down, size: 20),
                  items: List.generate(
                    daysInMonth(selectedYear, selectedMonth),
                    (index) => index + 1,
                  )
                      .map(
                        (day) => DropdownMenuItem<int>(
                          value: day,
                          child: Text(
                            day.toString(),
                            style: TextStyle(fontSize: Sizes.textSize_12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  value: selectedDay,
                  onChanged: onDayChanged,
                  validator: (value) {
                    if (value == null) return 'الرجاء اختيار اليوم';
                    return null;
                  },
                ),
              ),
              SizedBox(width: Sizes.width_4),
              // Month dropdown
              Expanded(
                flex: 2, // Month gets less space
                child: DropdownButtonFormField<int>(
                  decoration: fieldDecoration('الشهر'),
                  isExpanded: true, // Prevents overflow
                  icon: const Icon(Icons.arrow_drop_down, size: 20),
                  items: List.generate(12, (index) => index + 1)
                      .map(
                        (month) => DropdownMenuItem<int>(
                          value: month,
                          child: Text(
                            month.toString(),
                            style: TextStyle(fontSize: Sizes.textSize_12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  value: selectedMonth,
                  onChanged: onMonthChanged,
                  validator: (value) {
                    if (value == null) return 'الرجاء اختيار الشهر';
                    return null;
                  },
                ),
              ),
              SizedBox(width: Sizes.width_4),
              // Year dropdown - more space for 4 digits
              Expanded(
                flex: 3, // Year gets more space for 4 digits
                child: DropdownButtonFormField<int>(
                  decoration: fieldDecoration('السنة'),
                  isExpanded: true, // Prevents overflow
                  icon: const Icon(Icons.arrow_drop_down, size: 20),
                  items: List.generate(
                    10,
                    (index) => DateTime.now().year + index,
                  )
                      .map(
                        (year) => DropdownMenuItem<int>(
                          value: year,
                          child: Text(
                            year.toString(),
                            style: TextStyle(fontSize: Sizes.textSize_12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  value: selectedYear,
                  onChanged: onYearChanged,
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
