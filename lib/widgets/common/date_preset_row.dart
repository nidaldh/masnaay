import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/common/date_preset_button.dart';
import 'package:mahaly/utils/date_preset_utils.dart';
import 'package:mahaly/utils/sizes.dart';

class DatePresetRow extends StatelessWidget {
  final Function(DateTimeRange) onDateRangeSelected;
  final bool showThisYear;
  final bool showLast90Days;
  final bool enabled;

  const DatePresetRow({
    super.key,
    required this.onDateRangeSelected,
    this.showThisYear = false,
    this.showLast90Days = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: Sizes.width_8,
        children: [
          DatePresetButton(
            label: 'today'.tr(),
            onTap: () {
              final range = DatePresetUtils.today();
              onDateRangeSelected(range);
            },
            enabled: enabled,
          ),
          DatePresetButton(
            label: 'thisWeek'.tr(),
            onTap: () {
              final range = DatePresetUtils.thisWeek();
              onDateRangeSelected(range);
            },
            enabled: enabled,
          ),
          DatePresetButton(
            label: 'thisMonth'.tr(),
            onTap: () {
              final range = DatePresetUtils.thisMonth();
              onDateRangeSelected(range);
            },
            enabled: enabled,
          ),
          DatePresetButton(
            label: 'last30Days'.tr(),
            onTap: () {
              final range = DatePresetUtils.lastDays(30);
              onDateRangeSelected(range);
            },
            enabled: enabled,
          ),
          if (showLast90Days)
            DatePresetButton(
              label: 'last90Days'.tr(),
              onTap: () {
                final range = DatePresetUtils.lastDays(90);
                onDateRangeSelected(range);
              },
              enabled: enabled,
            ),
          if (showThisYear)
            DatePresetButton(
              label: 'thisYear'.tr(),
              onTap: () {
                final range = DatePresetUtils.thisYear();
                onDateRangeSelected(range);
              },
              enabled: enabled,
            ),
        ],
      ),
    );
  }
}
