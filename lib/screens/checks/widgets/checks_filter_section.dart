import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/const/enums.dart';

class ChecksFilterSection extends StatelessWidget {
  final CheckStatus? selectedStatus;
  final DateTimeRange? dateRange;
  final RangeValues? amountRange;
  final Function(CheckStatus?) onStatusChanged;
  final Function(DateTimeRange?) onDateRangeChanged;
  final Function(RangeValues?) onAmountRangeChanged;
  final VoidCallback onResetFilters;
  const ChecksFilterSection({
    super.key,
    this.selectedStatus,
    this.dateRange,
    this.amountRange,
    required this.onStatusChanged,
    required this.onDateRangeChanged,
    required this.onAmountRangeChanged,
    required this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_12),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'advancedFilters'.tr(),
                style: theme.textTheme.titleMedium,
              ),
              TextButton.icon(
                onPressed: onResetFilters,
                icon: const Icon(Icons.clear),
                label: Text('resetFilters'.tr()),
              ),
            ],
          ),

          SizedBox(height: Sizes.height_16),

          // Status filter
          _buildStatusFilter(theme),

          SizedBox(height: Sizes.height_16),

          // Date range filter
          _buildDateRangeFilter(theme),

          SizedBox(height: Sizes.height_16),

          // Amount range filter
          _buildAmountRangeFilter(theme),
        ],
      ),
    );
  }

  Widget _buildStatusFilter(ThemeData theme) {
    final filters = [
      {'status': null, 'label': 'all'.tr()},
      {'status': CheckStatus.pending, 'label': 'filterPending'.tr()},
      {'status': CheckStatus.cleared, 'label': 'filterCleared'.tr()},
      {'status': CheckStatus.bounced, 'label': 'filterBounced'.tr()},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'statusFilter'.tr(),
          style: theme.textTheme.titleSmall,
        ),
        SizedBox(height: Sizes.height_8),
        Wrap(
          spacing: Sizes.paddingAll_8,
          children: filters.map((filter) {
            final status = filter['status'] as CheckStatus?;
            final isSelected = selectedStatus == status;

            return FilterChip(
              label: Text(filter['label'] as String),
              selected: isSelected,
              onSelected: (selected) {
                onStatusChanged(selected ? status : null);
              },
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              checkmarkColor: theme.colorScheme.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateRangeFilter(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'dateRange'.tr(),
          style: theme.textTheme.titleSmall,
        ),
        SizedBox(height: Sizes.height_8),
        Builder(
          builder: (context) => InkWell(
            onTap: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                initialDateRange: dateRange,
              );
              if (picked != null) {
                onDateRangeChanged(picked);
              }
            },
            borderRadius: BorderRadius.circular(Sizes.radius_8),
            child: Container(
              padding: EdgeInsets.all(Sizes.paddingAll_12),
              decoration: BoxDecoration(
                border: Border.all(color: theme.dividerColor),
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.date_range,
                    color: theme.colorScheme.primary,
                  ),
                  SizedBox(width: Sizes.width_8),
                  Expanded(
                    child: Text(
                      dateRange != null
                          ? '${dateRange!.start.toString().split(' ')[0]} - ${dateRange!.end.toString().split(' ')[0]}'
                          : 'selectDateRange'.tr(),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountRangeFilter(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'amountRange'.tr(),
          style: theme.textTheme.titleSmall,
        ),
        SizedBox(height: Sizes.height_8),
        RangeSlider(
          values: amountRange ?? const RangeValues(0, 100000),
          min: 0,
          max: 100000,
          divisions: 100,
          labels: RangeLabels(
            (amountRange?.start ?? 0).toStringAsFixed(0),
            (amountRange?.end ?? 100000).toStringAsFixed(0),
          ),
          onChanged: onAmountRangeChanged,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              (amountRange?.start ?? 0).toStringAsFixed(0),
              style: theme.textTheme.bodySmall,
            ),
            Text(
              (amountRange?.end ?? 100000).toStringAsFixed(0),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}
