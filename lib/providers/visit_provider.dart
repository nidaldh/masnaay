import 'package:flutter/material.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/services/visit_service.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/loading_state_manager.dart';

/// Provider for managing visit-related state and operations
class VisitProvider extends ChangeNotifier {
  final LoadingStateManager _loadingManager = LoadingStateManager();

  // Core data
  List<VisitModel> _allVisits = <VisitModel>[];
  List<VisitModel> visits = <VisitModel>[];

  // Search and filter state
  String _searchQuery = '';
  String _filterBy = 'all';
  DateTimeRange? _dateRange;
  String? _contactFilter;
  bool? _hasNotesFilter;

  // Add a flag to notify when filters change
  bool _filtersChanged = false;
  bool get filtersChanged => _filtersChanged;

  // Loading state getters
  bool get isLoading => _loadingManager.isLoading('visits');
  bool get isLoadingCreate => _loadingManager.isLoading('create_visit');
  bool get isDeleting => _loadingManager.isLoading('delete_visit');
  bool get isDeletingMultiple =>
      _loadingManager.isLoading('delete_multiple_visits');

  VisitProvider() {
    fetchVisits();
  }

  /// Create a new visit
  Future<FailedResponseModel?> createVisit(VisitModel visit) async {
    _loadingManager.setLoading('create_visit', true);
    notifyListeners();

    try {
      final result = await VisitService.create(visit.toJson());
      if (result.error == null && result.data != null) {
        await fetchVisits(); // Refresh the list to include the new visit
        return null;
      }
      return result.error;
    } catch (e) {
      return FailedResponseModel(
        success: false,
        message: 'Failed to create visit',
        errors: {},
      );
    } finally {
      _loadingManager.setLoading('create_visit', false);
      notifyListeners();
    }
  }

  /// Delete a visit by ID
  Future<FailedResponseModel?> deleteVisit(dynamic visitId) async {
    _loadingManager.setLoading('delete_visit', true);
    notifyListeners();

    try {
      final result = await VisitService.delete(visitId);
      if (result.error == null && result.data == true) {
        // Remove the visit from local lists
        fetchVisits();

        notifyListeners();
        return null;
      }
      return result.error;
    } catch (e) {
      return FailedResponseModel(
        success: false,
        message: 'Failed to delete visit',
        errors: {},
      );
    } finally {
      _loadingManager.setLoading('delete_visit', false);
      notifyListeners();
    }
  }

  /// Delete multiple visits by IDs
  Future<FailedResponseModel?> deleteMultipleVisits(
      List<dynamic> visitIds) async {
    _loadingManager.setLoading('delete_multiple_visits', true);
    notifyListeners();

    try {
      final result = await VisitService.deleteMultiple(visitIds);
      if (result.error == null && result.data == true) {
        // Remove the visits from local lists
        fetchVisits();

        notifyListeners();
        return null;
      }
      return result.error;
    } catch (e) {
      return FailedResponseModel(
        success: false,
        message: 'Failed to delete visits',
        errors: {},
      );
    } finally {
      _loadingManager.setLoading('delete_multiple_visits', false);
      notifyListeners();
    }
  }

  /// Fetch all visits with optional filters
  Future<void> fetchVisits({
    DateTimeRange? dateRange,
    String? contactFilter,
    bool? hasNotesFilter,
  }) async {
    _loadingManager.setLoading('visits', true);
    notifyListeners();

    try {
      // Update filter state
      if (dateRange != null) _dateRange = dateRange;
      if (contactFilter != null) _contactFilter = contactFilter;
      if (hasNotesFilter != null) _hasNotesFilter = hasNotesFilter;

      // Build query parameters for API
      Map<String, dynamic> queryParams = {};

      if (_dateRange != null) {
        queryParams['start_date'] = dateFormatter.format(_dateRange!.start);
        queryParams['end_date'] = dateFormatter.format(_dateRange!.end);
      }

      if (_contactFilter != null && _contactFilter!.isNotEmpty) {
        queryParams['contact_id'] = _contactFilter;
      }

      if (_hasNotesFilter != null) {
        queryParams['has_notes'] = _hasNotesFilter;
      }

      final result = await VisitService.getAll(queryParams: queryParams);
      if (result.error == null && result.data != null) {
        _allVisits = result.data!;
        _applyFiltersAndSort();
        // Reset filters changed flag after successful fetch
        _filtersChanged = false;
      } else {
        throw Exception(result.error?.message ?? 'Failed to fetch visits');
      }
    } catch (e) {
      debugPrint('Error fetching visits: $e');
      // Keep existing visits on error
    } finally {
      _loadingManager.setLoading('visits', false);
      notifyListeners();
    }
  }

  /// Search visits by query
  void searchVisits(String query) {
    _searchQuery = query.toLowerCase();
    _filtersChanged = true;
    _applyFiltersAndSort();
  }

  /// Filter visits by criteria
  void filterVisits(String filterBy) {
    _filterBy = filterBy;
    _filtersChanged = true;
    _applyFiltersAndSort();
  }

  /// Filter by date range
  void filterByDateRange(DateTimeRange? dateRange) {
    _dateRange = dateRange;
    _filtersChanged = true;
    fetchVisits(
      dateRange: dateRange,
      contactFilter: _contactFilter,
      hasNotesFilter: _hasNotesFilter,
    );
  }

  /// Filter by contact
  void filterByContact(String? contactId) {
    _contactFilter = contactId;
    _filtersChanged = true;
    fetchVisits(
      dateRange: _dateRange,
      contactFilter: contactId,
      hasNotesFilter: _hasNotesFilter,
    );
  }

  /// Filter by notes presence
  void filterByNotes(bool? hasNotes) {
    _hasNotesFilter = hasNotes;
    _filtersChanged = true;
    fetchVisits(
      dateRange: _dateRange,
      contactFilter: _contactFilter,
      hasNotesFilter: hasNotes,
    );
  }

  /// Clear all filters and search
  void clearFilters() {
    _searchQuery = '';
    _filterBy = 'all';
    _dateRange = null;
    _contactFilter = null;
    _hasNotesFilter = null;
    _filtersChanged = true;
    fetchVisits();
  }

  /// Apply all filters and sorting to the visits list
  void _applyFiltersAndSort() {
    List<VisitModel> filteredVisits = List.from(_allVisits);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filteredVisits = filteredVisits.where((visit) {
        final contactName = visit.contactName?.toLowerCase() ?? '';
        final userName = visit.userName?.toLowerCase() ?? '';
        final notes = visit.notes?.toLowerCase() ?? '';
        final visitDate = visit.getFormattedVisitDate().toLowerCase();

        return contactName.contains(_searchQuery) ||
            userName.contains(_searchQuery) ||
            notes.contains(_searchQuery) ||
            visitDate.contains(_searchQuery);
      }).toList();
    }

    // Apply date filter
    if (_filterBy != 'all') {
      final now = DateTime.now();
      filteredVisits = filteredVisits.where((visit) {
        final visitDate = visit.visitDate;

        switch (_filterBy) {
          case 'today':
            return visitDate.year == now.year &&
                visitDate.month == now.month &&
                visitDate.day == now.day;
          case 'week':
            final weekAgo = now.subtract(const Duration(days: 7));
            return visitDate.isAfter(weekAgo) &&
                visitDate.isBefore(now.add(const Duration(days: 1)));
          case 'month':
            return visitDate.year == now.year && visitDate.month == now.month;
          default:
            return true;
        }
      }).toList();
    }

    // Sort by newest first (default)
    filteredVisits.sort((a, b) => b.visitDate.compareTo(a.visitDate));

    visits = filteredVisits;
    notifyListeners();
  }

  /// Clear all data
  void clearAll() {
    _allVisits.clear();
    visits.clear();
    _searchQuery = '';
    _filterBy = 'all';
    _loadingManager.clearAll();
    notifyListeners();
  }

  /// Check if any operation is currently loading
  bool get hasAnyLoading => _loadingManager.hasAnyLoading;

  /// Get all loading states for debugging
  Map<String, bool> get loadingStates => _loadingManager.allStates;

  /// Method to reset the filters changed flag
  void resetFiltersChangedFlag() {
    _filtersChanged = false;
    notifyListeners();
  }
}
