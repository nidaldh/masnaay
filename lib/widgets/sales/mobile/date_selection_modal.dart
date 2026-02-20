import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';

/// Modal bottom sheet for date selection in mobile sale layout
class DateSelectionModal extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateChanged;

  const DateSelectionModal({
    super.key,
    this.selectedDate,
    required this.onDateChanged,
  });

  static void show(
    BuildContext context, {
    DateTime? selectedDate,
    required ValueChanged<DateTime?> onDateChanged,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Sizes.radius_24)),
      ),
      builder: (BuildContext context) {
        return DateSelectionModal(
          selectedDate: selectedDate,
          onDateChanged: onDateChanged,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'selectDate'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_16),
          // Date dropdowns
          DateDropdowns(
            selectedDate: selectedDate,
            onDateChanged: (date) {
              onDateChanged(date);
              Navigator.of(context).pop();
            },
            title: null,
            yearsInPast: 2,
            yearsInFuture: 0, // Don't allow future dates
          ),
          SizedBox(height: Sizes.height_16),
        ],
      ),
    );
  }
}
