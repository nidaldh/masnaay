import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/screens/visit/list/widgets/date_range_filter_section.dart';
import 'package:mahaly/screens/visit/list/widgets/contact_filter_section.dart';
import 'package:mahaly/screens/visit/list/widgets/notes_filter_section.dart';
import 'package:easy_localization/easy_localization.dart';

class VisitDesktopFilters extends StatefulWidget {
  final String selectedFilter;
  final DateTimeRange? selectedDateRange;
  final ContactModel? selectedContact;
  final bool? hasNotesFilter;
  final Function(String) onFilterChanged;
  final Function(DateTimeRange?) onDateRangeChanged;
  final Function(ContactModel?) onContactChanged;
  final Function(bool?) onNotesFilterChanged;
  final VoidCallback onClearFilters;

  const VisitDesktopFilters({
    super.key,
    required this.selectedFilter,
    required this.selectedDateRange,
    required this.selectedContact,
    required this.hasNotesFilter,
    required this.onFilterChanged,
    required this.onDateRangeChanged,
    required this.onContactChanged,
    required this.onNotesFilterChanged,
    required this.onClearFilters,
  });

  @override
  _VisitDesktopFiltersState createState() => _VisitDesktopFiltersState();
}

class _VisitDesktopFiltersState extends State<VisitDesktopFilters> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.filter_list,
                  size: Sizes.iconSize_20,
                  color: colors.primary,
                ),
                SizedBox(width: Sizes.width_8),
                Text(
                  'filters'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            SizedBox(height: Sizes.height_20),

            // Date Range Filter Section
            DateRangeFilterSection(
              selectedDateRange: widget.selectedDateRange,
              onDateRangeChanged: widget.onDateRangeChanged,
            ),

            SizedBox(height: Sizes.height_24),

            // Contact Filter Section
            ContactFilterSection(
              selectedContact: widget.selectedContact,
              onContactChanged: widget.onContactChanged,
            ),

            SizedBox(height: Sizes.height_24),

            // Notes Filter Section
            NotesFilterSection(
              hasNotesFilter: widget.hasNotesFilter,
              onNotesFilterChanged: widget.onNotesFilterChanged,
            ),

            SizedBox(height: Sizes.height_24),

            // Clear filters button
            if (widget.selectedFilter != 'all' ||
                widget.selectedDateRange != null ||
                widget.selectedContact != null ||
                widget.hasNotesFilter != null)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: widget.onClearFilters,
                  icon: Icon(Icons.clear_all, size: Sizes.iconSize_16),
                  label: Text('clearFilters'.tr()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.error,
                    side: BorderSide(color: colors.error),
                    padding: EdgeInsets.symmetric(vertical: Sizes.height_12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickFiltersSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'quickFilters'.tr()),
        SizedBox(height: Sizes.height_12),
        ..._buildFilterOptions(context),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  List<Widget> _buildFilterOptions(BuildContext context) {
    final filters = [
      {'key': 'all', 'label': 'all'.tr(), 'icon': Icons.all_inclusive},
      {'key': 'today', 'label': 'todaysVisits'.tr(), 'icon': Icons.today},
      {'key': 'week', 'label': 'visitsThisWeek'.tr(), 'icon': Icons.date_range},
      {
        'key': 'month',
        'label': 'visitsThisMonth'.tr(),
        'icon': Icons.calendar_month
      },
    ];

    return filters.map((filter) {
      return _buildFilterOption(
        context,
        filter['label'] as String,
        filter['key'] as String,
        filter['icon'] as IconData,
        widget.selectedFilter,
      );
    }).toList();
  }

  Widget _buildFilterOption(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    String currentFilter,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSelected = currentFilter == value;

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.height_8),
      child: InkWell(
        onTap: () => widget.onFilterChanged(value),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.paddingAll_12,
            vertical: Sizes.paddingAll_8,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primaryContainer.withOpacity(0.1)
                : colors.surface,
            borderRadius: BorderRadius.circular(Sizes.radius_8),
            border: Border.all(
              color:
                  isSelected ? colors.primary : colors.outline.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: Sizes.iconSize_16,
                color: isSelected ? colors.primary : colors.onSurfaceVariant,
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color:
                        isSelected ? colors.primary : colors.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : null,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  size: Sizes.iconSize_16,
                  color: colors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
