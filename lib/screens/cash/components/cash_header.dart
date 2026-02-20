import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:easy_localization/easy_localization.dart';

/// Widget for the cash layout header with title and export
class CashHeaderWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onExportExcel;

  const CashHeaderWidget({
    super.key,
    required this.title,
    required this.subtitle,
    this.onExportExcel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.primaryColor.withValues(alpha: 0.05),
            theme.primaryColor.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.primaryColor,
                      ),
                    ),
                    SizedBox(height: Sizes.height_8),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (onExportExcel != null)
                ElevatedButton.icon(
                  icon: const Icon(Icons.download_for_offline_outlined),
                  label: Text('exportExcel'.tr()),
                  onPressed: onExportExcel,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_24,
                      vertical: Sizes.paddingAll_12,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget for date filter section
class CashDateFilterWidget extends StatelessWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final ValueChanged<DateTime?> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;
  final VoidCallback onRefresh;

  const CashDateFilterWidget({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_32),
      child: Card(
        elevation: Sizes.elevation_1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          side: BorderSide(
            color: theme.dividerColor.withValues(alpha: 0.3),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Row(
            children: [
              Icon(
                Icons.date_range,
                color: theme.primaryColor,
                size: Sizes.iconSize_20,
              ),
              SizedBox(width: Sizes.width_12),
              Text(
                'selectDateRange'.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: Sizes.width_24),
              SizedBox(
                width: Sizes.width_255,
                child: DateDropdowns(
                  title: 'startDate'.tr(),
                  selectedDate: startDate,
                  onDateChanged: onStartDateChanged,
                  yearsInPast: 5,
                  yearsInFuture: 0,
                ),
              ),
              SizedBox(width: Sizes.width_16),
              SizedBox(
                width: Sizes.width_255,
                child: DateDropdowns(
                  title: 'endDate'.tr(),
                  selectedDate: endDate,
                  onDateChanged: onEndDateChanged,
                  yearsInPast: 5,
                  yearsInFuture: 0,
                ),
              ),
              SizedBox(width: Sizes.width_16),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: Text('refresh'.tr()),
                onPressed: onRefresh,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_16,
                    vertical: Sizes.paddingAll_12,
                  ),
                  textStyle: theme.textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Complete header section combining title and date filter
class CashCompleteHeaderWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final DateTime? startDate;
  final DateTime? endDate;
  final ValueChanged<DateTime?> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;
  final VoidCallback onRefresh;
  final VoidCallback? onExportExcel;

  const CashCompleteHeaderWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onRefresh,
    this.onExportExcel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CashHeaderWidget(
          title: title,
          subtitle: subtitle,
          onExportExcel: onExportExcel,
        ),
        SizedBox(height: Sizes.height_24),
        CashDateFilterWidget(
          startDate: startDate,
          endDate: endDate,
          onStartDateChanged: onStartDateChanged,
          onEndDateChanged: onEndDateChanged,
          onRefresh: onRefresh,
        ),
      ],
    );
  }
}
