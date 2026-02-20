import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

/// Widget for displaying the selected date in mobile sale footer
class DateDisplayRow extends StatelessWidget {
  final DateTime? selectedDate;

  const DateDisplayRow({
    super.key,
    this.selectedDate,
  });

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    if (selectedDate == null) return SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_12,
        vertical: Sizes.paddingAll_8,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 50),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today,
            size: Sizes.iconSize_16,
            color: colorScheme.primary,
          ),
          SizedBox(width: Sizes.width_8),
          Text(
            'orderDate'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          Spacer(),
          Text(
            _isToday(selectedDate!)
                ? 'today'.tr()
                : dateFormatter.format(selectedDate!),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
          ),
        ],
      ),
    );
  }
}
