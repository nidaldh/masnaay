import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/providers/visit_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/visit/list/widgets/visit_list_item_mobile.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/widgets/empty_state_widget.dart';
import 'package:mahaly/widgets/common/loading_state_widget.dart';
import 'package:mahaly/screens/visit/list/widgets/mobile_filter_bottom_sheet.dart';
import 'package:mahaly/screens/visit/list/widgets/mobile_filter_summary.dart';
import 'package:mahaly/screens/visit/add_visit/add_visit_screen.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';
import 'package:easy_localization/easy_localization.dart';

class VisitListMobileLayout extends StatefulWidget {
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final Function(String) onFilterChanged;
  final VoidCallback onClearFilters;
  final String searchQuery;
  final String filterBy;

  const VisitListMobileLayout({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onClearFilters,
    required this.searchQuery,
    required this.filterBy,
  });

  @override
  _VisitListMobileLayoutState createState() => _VisitListMobileLayoutState();
}

class _VisitListMobileLayoutState extends State<VisitListMobileLayout> {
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
      actions: [
        IconButton(
          onPressed: _showAdvancedFilters,
          icon: Icon(Icons.tune),
          tooltip: 'advancedFilters'.tr(),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () => visitProvider.fetchVisits(),
        child: Column(
          children: [
            // Filter summary
            MobileFilterSummary(
              searchQuery: widget.searchQuery,
              selectedFilter: widget.filterBy,
              selectedDateRange: _selectedDateRange,
              selectedContact: _selectedContact,
              hasNotesFilter: _hasNotesFilter,
              onClearFilters: _clearAllFilters,
              onShowFilters: _showAdvancedFilters,
            ),

            // Results summary
            if (widget.searchQuery.isNotEmpty ||
                widget.filterBy != 'all' ||
                _hasActiveFilters())
              Container(
                color: colors.surfaceContainerHighest.withAlpha(30),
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
                        widget.filterBy != 'all' ||
                        _hasActiveFilters())
                      TextButton(
                        onPressed: _clearAllFilters,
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

            // Visit list
            Expanded(
              child: visitProvider.isLoading
                  ? LoadingStateWidget(
                      skeletonHeights: [120, 120, 120, 120],
                      spacing: Sizes.height_12,
                    )
                  : visitProvider.visits.isEmpty
                      ? _buildEmptyState(context)
                      : _buildVisitListWithPagination(context, visitProvider),
            ),
          ],
        ),
      ),
      floatingActionButtons: [
        FloatingActionButton.extended(
          onPressed: () async {
            // Navigate to add visit screen
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const AddVisitScreen(),
              ),
            );

            // If visit was added successfully, refresh the list
            if (result == true) {
              context.read<VisitProvider>().fetchVisits();
            }
          },
          backgroundColor: theme.primaryColor,
          label: Text(
            'addVisit'.tr(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onPrimary,
            ),
          ),
          icon: Icon(Icons.add, color: colors.onPrimary),
        )
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return EmptyStateWidget(
      iconData: Icons.event_note_outlined,
      messageKey: widget.searchQuery.isNotEmpty || widget.filterBy != 'all'
          ? 'noVisitsFound'
          : 'noVisitsFound',
      buttonTextKey: 'addVisit',
      onPressed: () {
        // Navigate to add visit screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const AddVisitScreen(),
          ),
        );
      },
    );
  }

  Widget _buildVisitListWithPagination(
      BuildContext context, VisitProvider visitProvider) {
    final paginatedVisits = _getPaginatedVisits(visitProvider.visits);

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            itemCount: paginatedVisits.length,
            separatorBuilder: (context, index) =>
                SizedBox(height: Sizes.height_3),
            itemBuilder: (context, index) {
              final visit = paginatedVisits[index];
              return VisitListItemMobile(
                visit: visit,
                onTap: () => _navigateToVisitDetails(context, visit),
                onDeleted: () {
                  context.read<VisitProvider>().fetchVisits();
                },
              );
            },
          ),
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
        // Add haptic feedback for mobile
        HapticFeedback.lightImpact();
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

  void _navigateToVisitDetails(BuildContext context, VisitModel visit) {
    // TODO: Navigate to visit details screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('visitDetails'.tr()),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAdvancedFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MobileFilterBottomSheet(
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
        onClearFilters: _clearAllFilters,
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

  bool _hasActiveFilters() {
    return _selectedDateRange != null ||
        _selectedContact != null ||
        _hasNotesFilter != null;
  }
}
