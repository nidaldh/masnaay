import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class DateDropdowns extends StatelessWidget {
  final int? selectedDay;
  final int? selectedMonth;
  final int? selectedYear;
  final ValueChanged<int?> onDayChanged;
  final ValueChanged<int?> onMonthChanged;
  final ValueChanged<int?> onYearChanged;

  const DateDropdowns({
    super.key,
    this.selectedDay,
    this.selectedMonth,
    this.selectedYear,
    required this.onDayChanged,
    required this.onMonthChanged,
    required this.onYearChanged,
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
            horizontal: 12,
            vertical: 14,
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تاريخ الشيك',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.primaryColorDark,
          ),
        ),
        Row(
          spacing: Sizes.width_8,
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                decoration: fieldDecoration('اليوم'),
                items: List.generate(
                  daysInMonth(selectedYear, selectedMonth),
                  (index) => index + 1,
                )
                    .map(
                      (day) => DropdownMenuItem<int>(
                        value: day,
                        child: Text(day.toString()),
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
            Expanded(
              child: DropdownButtonFormField<int>(
                decoration: fieldDecoration('الشهر'),
                items: List.generate(12, (index) => index + 1)
                    .map(
                      (month) => DropdownMenuItem<int>(
                        value: month,
                        child: Text(month.toString()),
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
            Expanded(
              child: DropdownButtonFormField<int>(
                decoration: fieldDecoration('السنة'),
                items: List.generate(
                  10,
                  (index) => DateTime.now().year + index,
                )
                    .map(
                      (year) => DropdownMenuItem<int>(
                        value: year,
                        child: Text(year.toString()),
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
      ],
    );
  }
}
