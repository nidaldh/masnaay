import 'package:flutter/material.dart';
import 'package:mahaly/providers/visit_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/widgets/empty_state_widget.dart';
import 'package:mahaly/widgets/common/loading_state_widget.dart';
import 'package:mahaly/screens/visit/list/widgets/visit_desktop_filters.dart';
import 'package:mahaly/screens/visit/list/widgets/visit_table_view.dart';
import 'package:mahaly/screens/visit/add_visit/add_visit_screen.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';
import 'package:easy_localization/easy_localization.dart';

class VisitListDesktopLayout extends StatefulWidget {
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final Function(String) onFilterChanged;
  final VoidCallback onClearFilters;
  final String searchQuery;
  final String filterBy;

  const VisitListDesktopLayout({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onClearFilters,
    required this.searchQuery,
    required this.filterBy,
  });

  @override
  _VisitListDesktopLayoutState createState() => _VisitListDesktopLayoutState();
}

class _VisitListDesktopLayoutState extends State<VisitListDesktopLayout> {
  Set<VisitModel> _selectedVisits = {};
  DateTimeRange? _selectedDateRange;
  ContactModel? _selectedContact;
  bool? _hasNotesFilter;

  // Pagination state
  int _currentPage = 1;
  int _rowsPerPage = 25;

  // Store provider reference to safely access in dispose
  VisitProvider? _visitProvider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visitProvider = context.read<VisitProvider>();
    _visitProvider?.addListener(_onProviderChanged);
  }

  @override
  void dispose() {
    _visitProvider?.removeListener(_onProviderChanged);
    super.dispose();
  }

  void _onProviderChanged() {
    // Reset to first page when filters change
    if (_visitProvider?.filtersChanged == true) {
      setState(() {
        _currentPage = 1;
      });
      // Reset the flag after handling the change
      _visitProvider?.resetFiltersChangedFlag();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final visitProvider = Provider.of<VisitProvider>(context);

    return BaseScreen(
        title: 'visits'.tr(),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Sizes.width_16,
          children: [
            // Left sidebar with filters
            Expanded(
              flex: 1,
              child: Container(
                // width: Sizes.width_300,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  border: Border(
                    right: BorderSide(
                      color: colors.outline.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: VisitDesktopFilters(
                  selectedFilter: widget.filterBy,
                  selectedDateRange: _selectedDateRange,
                  selectedContact: _selectedContact,
                  hasNotesFilter: _hasNotesFilter,
                  onFilterChanged: widget.onFilterChanged,
                  onDateRangeChanged: (range) {
                    setState(() {
                      _selectedDateRange = range;
                    });
                    context.read<VisitProvider>().filterByDateRange(range);
                  },
                  onContactChanged: (contact) {
                    setState(() {
                      _selectedContact = contact;
                    });
                    context
                        .read<VisitProvider>()
                        .filterByContact(contact?.id?.toString());
                  },
                  onNotesFilterChanged: (hasNotes) {
                    setState(() {
                      _hasNotesFilter = hasNotes;
                    });
                    context.read<VisitProvider>().filterByNotes(hasNotes);
                  },
                  onClearFilters: () {
                    setState(() {
                      _selectedDateRange = null;
                      _selectedContact = null;
                      _hasNotesFilter = null;
                    });
                    widget.onClearFilters();
                  },
                ),
              ),
            ),

            // Main content area
            Expanded(
              flex: 3,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    // Results summary
                    if (widget.searchQuery.isNotEmpty ||
                        widget.filterBy != 'all')
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_16,
                          vertical: Sizes.paddingAll_8,
                        ),
                        color: colors.surfaceContainerHighest.withOpacity(0.3),
                        child: Row(
                          children: [
                            Icon(
                              Icons.filter_list,
                              size: Sizes.iconSize_16,
                              color: colors.onSurfaceVariant,
                            ),
                            SizedBox(width: Sizes.width_8),
                            Expanded(
                              child: Text(
                                _getResultsSummary(visitProvider.visits.length),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (widget.searchQuery.isNotEmpty ||
                                widget.filterBy != 'all')
                              TextButton(
                                onPressed: widget.onClearFilters,
                                child: Text(
                                  'clearFilters'.tr(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                    // Content area
                    visitProvider.isLoading
                        ? LoadingStateWidget(
                            skeletonHeights: [60, 60, 60, 60, 60],
                            spacing: Sizes.height_8,
                          )
                        : visitProvider.visits.isEmpty
                            ? _buildEmptyState(context)
                            : _buildContentWithPagination(
                                context, visitProvider)
                  ],
                ),
              ),
            ),
          ],
        ));
  }

  Widget _buildEmptyState(BuildContext context) {
    return EmptyStateWidget(
      iconData: Icons.event_note_outlined,
      messageKey: widget.searchQuery.isNotEmpty || widget.filterBy != 'all'
          ? 'noVisitsFound'
          : 'noVisitsFound',
      buttonTextKey: 'addVisit',
      onPressed: () => _navigateToAddVisit(context),
    );
  }

  String _getResultsSummary(int count) {
    if (widget.searchQuery.isNotEmpty && widget.filterBy != 'all') {
      return 'searchAndFilterResults'.tr(args: [count.toString()]);
    } else if (widget.searchQuery.isNotEmpty) {
      return 'searchResults'.tr(args: [count.toString()]);
    } else if (widget.filterBy != 'all') {
      return 'filterResults'.tr(args: [count.toString()]);
    }
    return 'totalVisits'.tr(args: [count.toString()]);
  }

  void _navigateToAddVisit(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AddVisitScreen(),
      ),
    );
  }

  Widget _buildContentWithPagination(
      BuildContext context, VisitProvider visitProvider) {
    final paginatedVisits = _getPaginatedVisits(visitProvider.visits);

    return Column(
      children: [
        VisitTableView(
          visits: paginatedVisits,
          selectedVisits: _selectedVisits,
          onSelectionChanged: (selected) {
            setState(() => _selectedVisits = selected);
          },
          onDeleted: () {
            // Refresh the list after deletion
            context.read<VisitProvider>().fetchVisits();
          },
        ),
        if (visitProvider.visits.length > _rowsPerPage)
          _buildPaginationControls(visitProvider.visits.length),
      ],
    );
  }

  List<VisitModel> _getPaginatedVisits(List<VisitModel> allVisits) {
    final int startIndex = (_currentPage - 1) * _rowsPerPage;
    final int endIndex = startIndex + _rowsPerPage > allVisits.length
        ? allVisits.length
        : startIndex + _rowsPerPage;
    return allVisits.sublist(startIndex, endIndex);
  }

  Widget _buildPaginationControls(int totalVisits) {
    final int totalPages = (totalVisits / _rowsPerPage).ceil();

    return PaginationControls(
      currentPage: _currentPage - 1, // Convert to 0-based index
      totalPages: totalPages,
      onPageChanged: (page) {
        setState(() {
          _currentPage = page + 1; // Convert back to 1-based index
        });
      },
      rowsPerPage: _rowsPerPage,
      onRowsPerPageChanged: (newValue) {
        setState(() {
          _rowsPerPage = newValue;
          _currentPage = 1; // Reset to first page
        });
      },
      totalItems: totalVisits,
      currentItemsCount:
          _getPaginatedVisits(_visitProvider?.visits ?? []).length,
    );
  }
}
