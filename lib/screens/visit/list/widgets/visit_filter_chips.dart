import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class VisitFilterChips extends StatelessWidget {
  final String selectedFilter;
  final bool? hasNotesFilter;
  final Function(String) onFilterChanged;
  final Function(bool?) onNotesFilterChanged;
  final VoidCallback onClearFilters;

  const VisitFilterChips({
    super.key,
    required this.selectedFilter,
    required this.hasNotesFilter,
    required this.onFilterChanged,
    required this.onNotesFilterChanged,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final dateFilters = [
      {'key': 'all', 'label': 'all'.tr(), 'icon': Icons.all_inclusive},
      {'key': 'today', 'label': 'todaysVisits'.tr(), 'icon': Icons.today},
      {'key': 'week', 'label': 'visitsThisWeek'.tr(), 'icon': Icons.date_range},
      {
        'key': 'month',
        'label': 'visitsThisMonth'.tr(),
        'icon': Icons.calendar_month
      },
    ];

    final notesFilters = [
      {'key': null, 'label': 'all'.tr(), 'icon': Icons.all_inclusive},
      {'key': true, 'label': 'withNotes'.tr(), 'icon': Icons.note},
      {'key': false, 'label': 'withoutNotes'.tr(), 'icon': Icons.note_outlined},
    ];

    return Column(
      children: [
        // Date filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...dateFilters.map((filter) {
                final isSelected = selectedFilter == filter['key'];
                return Padding(
                  padding: EdgeInsets.only(right: Sizes.paddingAll_8),
                  child: FilterChip(
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        onFilterChanged(filter['key'] as String);
                      }
                    },
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          filter['icon'] as IconData,
                          size: Sizes.iconSize_16,
                          color: isSelected
                              ? colors.onPrimary
                              : colors.onSurfaceVariant,
                        ),
                        SizedBox(width: Sizes.width_4),
                        Text(
                          filter['label'] as String,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? colors.onPrimary
                                : colors.onSurfaceVariant,
                            fontWeight: isSelected ? FontWeight.w600 : null,
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: colors.surface,
                    selectedColor: colors.primary,
                    checkmarkColor: colors.onPrimary,
                    side: BorderSide(
                      color: isSelected
                          ? colors.primary
                          : colors.outline.withOpacity(0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_20),
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),

        SizedBox(height: Sizes.height_8),

        // Notes filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...notesFilters.map((filter) {
                final isSelected = hasNotesFilter == filter['key'];
                return Padding(
                  padding: EdgeInsets.only(right: Sizes.paddingAll_8),
                  child: FilterChip(
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        onNotesFilterChanged(filter['key'] as bool?);
                      }
                    },
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          filter['icon'] as IconData,
                          size: Sizes.iconSize_16,
                          color: isSelected
                              ? colors.onSecondary
                              : colors.onSurfaceVariant,
                        ),
                        SizedBox(width: Sizes.width_4),
                        Text(
                          filter['label'] as String,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? colors.onSecondary
                                : colors.onSurfaceVariant,
                            fontWeight: isSelected ? FontWeight.w600 : null,
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: colors.surface,
                    selectedColor: colors.secondary,
                    checkmarkColor: colors.onSecondary,
                    side: BorderSide(
                      color: isSelected
                          ? colors.secondary
                          : colors.outline.withOpacity(0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_20),
                    ),
                  ),
                );
              }).toList(),

              // Clear filters button
              if (selectedFilter != 'all' || hasNotesFilter != null)
                Padding(
                  padding: EdgeInsets.only(left: Sizes.paddingAll_8),
                  child: ActionChip(
                    onPressed: onClearFilters,
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.clear_all,
                          size: Sizes.iconSize_16,
                          color: colors.error,
                        ),
                        SizedBox(width: Sizes.width_4),
                        Text(
                          'clearFilters'.tr(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: colors.errorContainer.withOpacity(0.1),
                    side: BorderSide(
                      color: colors.error.withOpacity(0.3),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_20),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
