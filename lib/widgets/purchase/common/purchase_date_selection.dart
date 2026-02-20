import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseDateSelection extends StatelessWidget {
  final DateTime selectedDate;
  final Function(DateTime?) onDateChanged;
  final bool isCompact;

  const PurchaseDateSelection({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'invoiceDate'.tr(),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: isCompact ? Sizes.height_8 : Sizes.height_16),
        DateDropdowns(
          selectedDate: selectedDate,
          onDateChanged: onDateChanged,
        ),
      ],
    );
  }
}
