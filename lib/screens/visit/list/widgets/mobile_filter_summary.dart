import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:easy_localization/easy_localization.dart';

class MobileFilterSummary extends StatelessWidget {
  final String searchQuery;
  final String selectedFilter;
  final DateTimeRange? selectedDateRange;
  final ContactModel? selectedContact;
  final bool? hasNotesFilter;
  final VoidCallback onClearFilters;
  final VoidCallback onShowFilters;

  const MobileFilterSummary({
    super.key,
    required this.searchQuery,
    required this.selectedFilter,
    required this.selectedDateRange,
    required this.selectedContact,
    required this.hasNotesFilter,
    required this.onClearFilters,
    required this.onShowFilters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasActiveFilters = _hasActiveFilters();

    if (!hasActiveFilters) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        border: Border.all(
          color: colors.primary.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.filter_list,
                size: Sizes.iconSize_16,
                color: colors.primary,
              ),
              SizedBox(width: Sizes.width_8),
              Text(
                'activeFilters'.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onShowFilters,
                child: Text(
                  'editFilters'.tr(),
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_8),
          Wrap(
            spacing: Sizes.width_8,
            runSpacing: Sizes.height_4,
            children: _buildActiveFilterChips(context),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActiveFilterChips(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final chips = <Widget>[];

    // Search query chip
    if (searchQuery.isNotEmpty) {
      chips.add(_buildFilterChip(
        context,
        'search: $searchQuery',
        Icons.search,
        colors.secondary,
        onRemove: () {
          // This would need to be handled by parent
        },
      ));
    }

    // Date filter chip
    if (selectedFilter != 'all') {
      final filterLabels = {
        'today': 'todaysVisits'.tr(),
        'week': 'visitsThisWeek'.tr(),
        'month': 'visitsThisMonth'.tr(),
      };
      chips.add(_buildFilterChip(
        context,
        filterLabels[selectedFilter] ?? selectedFilter,
        Icons.calendar_today,
        colors.primary,
        onRemove: () {
          // This would need to be handled by parent
        },
      ));
    }

    // Date range chip
    if (selectedDateRange != null) {
      final startDate = DateFormat('MMM dd').format(selectedDateRange!.start);
      final endDate = DateFormat('MMM dd, yyyy').format(selectedDateRange!.end);
      chips.add(_buildFilterChip(
        context,
        '$startDate - $endDate',
        Icons.date_range,
        colors.primary,
        onRemove: () {
          // This would need to be handled by parent
        },
      ));
    }

    // Contact chip
    if (selectedContact != null) {
      chips.add(_buildFilterChip(
        context,
        selectedContact?.name ?? 'unknown'.tr(),
        Icons.person,
        colors.primary,
        onRemove: () {
          // This would need to be handled by parent
        },
      ));
    }

    // Notes filter chip
    if (hasNotesFilter != null) {
      final label = hasNotesFilter! ? 'withNotes'.tr() : 'withoutNotes'.tr();
      chips.add(_buildFilterChip(
        context,
        label,
        hasNotesFilter! ? Icons.note : Icons.note_outlined,
        colors.primary,
        onRemove: () {
          // This would need to be handled by parent
        },
      ));
    }

    // Clear all button
    if (chips.isNotEmpty) {
      chips.add(
        ActionChip(
          onPressed: onClearFilters,
          label: Text(
            'clearAll'.tr(),
            style: TextStyle(
              color: colors.error,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: colors.errorContainer.withOpacity(0.1),
          side: BorderSide(
            color: colors.error.withOpacity(0.3),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_16),
          ),
        ),
      );
    }

    return chips;
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    IconData icon,
    Color color, {
    required VoidCallback onRemove,
  }) {
    final theme = Theme.of(context);

    return Chip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: Sizes.iconSize_14,
            color: color,
          ),
          SizedBox(width: Sizes.width_4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: Sizes.width_4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(
              Icons.close,
              size: Sizes.iconSize_14,
              color: color,
            ),
          ),
        ],
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(
        color: color.withOpacity(0.3),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
    );
  }

  bool _hasActiveFilters() {
    return searchQuery.isNotEmpty ||
        selectedFilter != 'all' ||
        selectedDateRange != null ||
        selectedContact != null ||
        hasNotesFilter != null;
  }
}
