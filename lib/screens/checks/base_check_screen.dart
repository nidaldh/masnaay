import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/enums.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/checks/utils/checks_utils.dart';
import 'package:mahaly/screens/checks/widgets/checks_empty_state.dart';
import 'package:mahaly/screens/checks/widgets/checks_search_and_filter_section.dart';
import 'package:mahaly/services/checks_service.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/screens/checks/layouts/checks_mobile_layout.dart';
import 'package:mahaly/screens/checks/layouts/checks_desktop_layout.dart';

abstract class BaseChecksScreen extends StatefulWidget {
  const BaseChecksScreen({
    super.key,
    this.initialStatus = CheckStatus.pending,
  });

  final CheckStatus? initialStatus;

  ChecksService get checksService;

  String get screenTitle;

  @override
  _BaseChecksScreenState createState() => _BaseChecksScreenState();
}

class _BaseChecksScreenState extends State<BaseChecksScreen>
    with SingleTickerProviderStateMixin {
  bool isLoading = true;
  List<CheckModel> checks = [];
  DateTime? selectedDate;
  int? isEditingDateIndex;
  CheckStatus? _selectedStatus;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;

    fetchChecks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchChecks() async {
    setState(() => isLoading = true);

    try {
      final result = await widget.checksService.getAll(status: _selectedStatus);

      if (result.error != null) {
        _showErrorSnackbar(result.error!.message ?? 'Failed to load checks');
      } else if (result.data != null) {
        setState(() {
          checks = result.data!.checks;
        });
      }
    } catch (e) {
      _showErrorSnackbar('failedToLoadChecks'.tr());
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  List<CheckModel> get filteredChecks {
    return ChecksUtils.filterChecksByQuery(checks, _searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    final groupedChecks = groupChecksByMonthYear(filteredChecks);

    return BaseScreen(
      title: widget.screenTitle,
      body: ResponsiveBuilder(
        mobileBuilder: (context) => ChecksMobileLayout(
          checks: filteredChecks,
          onStatusUpdate: (check, status) {
            _showStatusConfirmationDialog(check, status);
          },
          onDateUpdate: (check, date) {
            setState(() {
              selectedDate = date;
            });
          },
          onUpdateCheckDueDate: updateCheckDueDate,
          onUpdateCheckStatus: updateCheckStatus,
          onToggleEdit: _toggleEditMode,
          isEditingDateIndex: isEditingDateIndex,
          selectedDate: selectedDate,
          groupedChecks: groupedChecks,
          isLoading: isLoading,
          searchAndFilterSection: ChecksSearchAndFilterSection(
            searchController: _searchController,
            searchQuery: _searchQuery,
            selectedStatus: _selectedStatus,
            onSearchChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            onSearchClear: () {
              setState(() {
                _searchController.clear();
                _searchQuery = '';
              });
            },
            onStatusChanged: (status) {
              setState(() {
                _selectedStatus = status;
              });
              fetchChecks();
            },
          ),
          emptyStateWidget: ChecksEmptyState(
            onRefresh: fetchChecks,
          ),
        ),
        desktopBuilder: (context) => ChecksDesktopLayout(
          checks: filteredChecks,
          onStatusUpdate: (check, status) {
            _showStatusConfirmationDialog(check, status);
          },
          onDateUpdate: (check, date) {
            setState(() {
              selectedDate = date;
            });
          },
          onUpdateCheckDueDate: updateCheckDueDate,
          onUpdateCheckStatus: updateCheckStatus,
          isEditingDateIndex: isEditingDateIndex,
          selectedDate: selectedDate,
          groupedChecks: groupedChecks,
          isLoading: isLoading,
          searchAndFilterSection: ChecksSearchAndFilterSection(
            searchController: _searchController,
            searchQuery: _searchQuery,
            selectedStatus: _selectedStatus,
            onSearchChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            onSearchClear: () {
              setState(() {
                _searchController.clear();
                _searchQuery = '';
              });
            },
            onStatusChanged: (status) {
              setState(() {
                _selectedStatus = status;
              });
              fetchChecks();
            },
          ),
          emptyStateWidget: ChecksEmptyState(
            onRefresh: fetchChecks,
          ),
        ),
      ),
    );
  }

  Future<void> updateCheckDueDate(int id, DateTime newDueDate) async {
    try {
      final result = await widget.checksService.updateDueDate(id, newDueDate);

      if (result.error != null) {
        _showErrorSnackbar(
            result.error!.message ?? 'Failed to update check due date');
      } else {
        // Clear editing state after successful update
        setState(() {
          isEditingDateIndex = null;
          selectedDate = null;
        });
        fetchChecks();
      }
    } catch (e) {
      _showErrorSnackbar('Failed to update check due date');
    }
  }

  Future<void> updateCheckStatus(int id, CheckStatus status) async {
    try {
      final result = await widget.checksService.updateStatus(id, status);

      if (result.error != null) {
        _showErrorSnackbar(
            result.error!.message ?? 'Failed to update check status');
      } else {
        fetchChecks();
      }
    } catch (e) {
      _showErrorSnackbar('Failed to update check status');
    }
  }

  void _toggleEditMode(int checkId) {
    setState(() {
      if (isEditingDateIndex == checkId) {
        // If already editing this check, cancel editing
        isEditingDateIndex = null;
        selectedDate = null;
      } else {
        // Start editing this check
        isEditingDateIndex = checkId;
        // Find the check and set initial selected date
        final check = checks.firstWhere((c) => c.id == checkId);
        selectedDate = check.dueDate;
      }
    });
  }

  void _showStatusConfirmationDialog(CheckModel check, CheckStatus newStatus) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('confirmStatusUpdateTitle'.tr()),
        content:
            Text('confirmStatusUpdateContent'.tr(args: [newStatus.name])),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () async {
              await updateCheckStatus(check.id, newStatus);
              Navigator.of(context).pop();
            },
            child: Text('confirm'.tr()),
          ),
        ],
      ),
    );
  }

  Map<String, Map<String, dynamic>> groupChecksByMonthYear(
      List<CheckModel> checks) {
    return ChecksUtils.groupChecksByMonthYear(checks);
  }
}
