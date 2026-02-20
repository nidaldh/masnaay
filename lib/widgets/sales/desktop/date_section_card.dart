import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';

/// Component for order date selection in desktop sale layout
class DateSectionCard extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateChanged;

  const DateSectionCard({
    super.key,
    this.selectedDate,
    required this.onDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: Sizes.height_16),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: OrderSummaryUtils.getSectionDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderSummaryUtils.buildSectionHeader(
            context,
            'orderDate'.tr(),
            Icons.calendar_today,
          ),
          SizedBox(height: Sizes.height_12),
          DateDropdowns(
            selectedDate: selectedDate,
            onDateChanged: onDateChanged,
            title: null, // No title since we have the section header
            yearsInPast: 2,
            yearsInFuture: 0, // Don't allow future dates
          ),
        ],
      ),
    );
  }
}
