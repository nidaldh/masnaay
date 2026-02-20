import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/common/date_preset_row.dart';

class ProductsSalesDateRangeSelector extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;
  final Function(DateTime) onStartDateChanged;
  final Function(DateTime) onEndDateChanged;
  final VoidCallback onApplyFilter;
  final bool showThisYear;

  const ProductsSalesDateRangeSelector({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onApplyFilter,
    this.showThisYear = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateDropdowns(context),
            _buildDatePresets(context),
            if (!showThisYear) ...[
              SizedBox(height: Sizes.height_16),
              _buildApplyButton(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateDropdowns(BuildContext context) {
    return Column(
      children: [
        DateDropdowns(
          title: 'startDate'.tr(),
          selectedDate: startDate,
          onDateChanged: (date) {
            if (date != null) {
              onStartDateChanged(date);
            }
          },
        ),
        SizedBox(height: Sizes.height_12),
        DateDropdowns(
          title: 'endDate'.tr(),
          selectedDate: endDate,
          onDateChanged: (date) {
            if (date != null) {
              onEndDateChanged(date);
            }
          },
        ),
      ],
    );
  }

  Widget _buildDatePresets(BuildContext context) {
    return DatePresetRow(
      onDateRangeSelected: (range) {
        onStartDateChanged(range.start);
        onEndDateChanged(range.end);
        onApplyFilter();
      },
      showThisYear: showThisYear,
      showLast90Days: true,
    );
  }

  Widget _buildApplyButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Sizes.height_50, // Touch-friendly height
      child: ElevatedButton(
        onPressed: onApplyFilter,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
        ),
        child: Text(
          'applyFilter'.tr(),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }
}

class ProductsSalesDateRangeSelectorDesktop extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;
  final Function(DateTime) onStartDateChanged;
  final Function(DateTime) onEndDateChanged;
  final VoidCallback onApplyFilter;

  const ProductsSalesDateRangeSelectorDesktop({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onApplyFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'reportRange'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[800],
                  ),
            ),
            SizedBox(height: Sizes.height_16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DateDropdowns(
                    title: 'startDate'.tr(),
                    selectedDate: startDate,
                    onDateChanged: (date) {
                      if (date != null) {
                        onStartDateChanged(date);
                      }
                    },
                  ),
                ),
                SizedBox(width: Sizes.width_16),
                Expanded(
                  child: DateDropdowns(
                    title: 'endDate'.tr(),
                    selectedDate: endDate,
                    onDateChanged: (date) {
                      if (date != null) {
                        onEndDateChanged(date);
                      }
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            DatePresetRow(
              onDateRangeSelected: (range) {
                onStartDateChanged(range.start);
                onEndDateChanged(range.end);
                onApplyFilter();
              },
              showThisYear: true,
            ),
            SizedBox(height: Sizes.height_16),
            _buildApplyButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildApplyButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Sizes.height_50,
      child: ElevatedButton(
        onPressed: onApplyFilter,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
        ),
        child: Text(
          'applyFilter'.tr(),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }
}
