import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/screens/visit/list/widgets/date_range_filter_section.dart';
import 'package:mahaly/screens/visit/list/widgets/contact_filter_section.dart';
import 'package:mahaly/screens/visit/list/widgets/notes_filter_section.dart';
import 'package:easy_localization/easy_localization.dart';

class MobileFilterBottomSheet extends StatefulWidget {
  final String selectedFilter;
  final DateTimeRange? selectedDateRange;
  final ContactModel? selectedContact;
  final bool? hasNotesFilter;
  final Function(String) onFilterChanged;
  final Function(DateTimeRange?) onDateRangeChanged;
  final Function(ContactModel?) onContactChanged;
  final Function(bool?) onNotesFilterChanged;
  final VoidCallback onClearFilters;

  const MobileFilterBottomSheet({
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
  _MobileFilterBottomSheetState createState() =>
      _MobileFilterBottomSheetState();
}

class _MobileFilterBottomSheetState extends State<MobileFilterBottomSheet> {
  late DateTimeRange? _selectedDateRange;
  late ContactModel? _selectedContact;
  late bool? _hasNotesFilter;

  @override
  void initState() {
    super.initState();
    _selectedDateRange = widget.selectedDateRange;
    _selectedContact = widget.selectedContact;
    _hasNotesFilter = widget.hasNotesFilter;
  }

  @override
  void didUpdateWidget(covariant MobileFilterBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedDateRange != oldWidget.selectedDateRange) {
      _selectedDateRange = widget.selectedDateRange;
    }
    if (widget.selectedContact != oldWidget.selectedContact) {
      _selectedContact = widget.selectedContact;
    }
    if (widget.hasNotesFilter != oldWidget.hasNotesFilter) {
      _hasNotesFilter = widget.hasNotesFilter;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Sizes.radius_20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: Sizes.height_12),
            width: Sizes.size_40,
            height: Sizes.height_4,
            decoration: BoxDecoration(
              color: colors.outline.withOpacity(0.3),
              borderRadius: BorderRadius.circular(Sizes.radius_2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_20),
            child: Row(
              children: [
                Icon(
                  Icons.filter_list,
                  color: colors.primary,
                  size: Sizes.iconSize_24,
                ),
                SizedBox(width: Sizes.width_12),
                Text(
                  'filters'.tr(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _clearAllFilters,
                  child: Text(
                    'clearFilters'.tr(),
                    style: TextStyle(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Filters Section
                  SizedBox(height: Sizes.height_24),

                  // Date Range Filter Section
                  DateRangeFilterSection(
                    selectedDateRange: _selectedDateRange,
                    onDateRangeChanged: (range) {
                      setState(() {
                        _selectedDateRange = range;
                      });
                      widget.onDateRangeChanged(range);
                    },
                  ),

                  SizedBox(height: Sizes.height_24),

                  // Contact Filter Section
                  ContactFilterSection(
                    selectedContact: _selectedContact,
                    onContactChanged: (contact) {
                      setState(() {
                        _selectedContact = contact;
                      });
                      widget.onContactChanged(contact);
                    },
                  ),

                  SizedBox(height: Sizes.height_24),

                  // Notes Filter Section
                  NotesFilterSection(
                    hasNotesFilter: _hasNotesFilter,
                    onNotesFilterChanged: (hasNotes) {
                      setState(() {
                        _hasNotesFilter = hasNotes;
                      });
                      widget.onNotesFilterChanged(hasNotes);
                    },
                  ),

                  SizedBox(height: Sizes.height_32),
                ],
              ),
            ),
          ),

          // Apply Button
        ],
      ),
    );
  }

  void _clearAllFilters() {
    setState(() {
      _selectedDateRange = null;
      _selectedContact = null;
      _hasNotesFilter = null;
    });
    widget.onClearFilters();
  }
}
