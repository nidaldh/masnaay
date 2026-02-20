import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/const/enums.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mahaly/widgets/checks/due_date_editor.dart';
import 'package:mahaly/widgets/checks/check_action_buttons.dart';
import 'package:mahaly/widgets/checks/check_info_card.dart';
import 'package:mahaly/widgets/checks/check_list_item_panel.dart';
import 'package:mahaly/widgets/checks/checks_expansion_list.dart';
import 'package:mahaly/widgets/checks/checks_group_card.dart';
import 'package:mahaly/widgets/checks/checks_filter_chips.dart';
import 'package:mahaly/widgets/checks/checks_search_field.dart';

abstract class BaseChecksScreen extends StatefulWidget {
  const BaseChecksScreen({
    super.key,
    this.initialStatus = CheckStatus.pending,
  });

  final CheckStatus? initialStatus;

  String get apiEndpoint;

  String get screenTitle;

  @override
  _BaseChecksScreenState createState() => _BaseChecksScreenState();
}

class _BaseChecksScreenState extends State<BaseChecksScreen>
    with SingleTickerProviderStateMixin {
  bool isLoading = true;
  List<CheckModel> checks = [];
  late Map<dynamic, bool> _expandedChecks;
  DateTime? selectedDate;
  int? isEditingDateIndex;
  CheckStatus? _selectedStatus;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _expandedChecks = {};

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
      final queryParams = <String, dynamic>{};
      if (_selectedStatus != null) {
        queryParams['status'] = _selectedStatus!.code;
      }

      final response = await ApiClient.get(
        widget.apiEndpoint,
        query: queryParams,
      );

      if (response.statusCode == 200) {
        final rawList = response.data['checks'] as List;
        final loadedChecks =
            rawList.map((json) => CheckModel.fromJson(json)).toList();

        setState(() {
          checks = loadedChecks;
          _expandedChecks = {for (var check in checks) check.id: false};
        });

        HapticFeedback.mediumImpact();
      }
    } catch (e) {
      _showErrorSnackbar('Failed to load checks');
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
    if (_searchQuery.isEmpty) return checks;

    return checks.where((check) {
      final lowerQuery = _searchQuery.toLowerCase();
      final checkNumber = check.checkNumber.toLowerCase();
      final issuer = check.issuerName?.toLowerCase() ?? '';
      final bank = check.bank?.nameAr.toLowerCase() ?? '';

      return checkNumber.contains(lowerQuery) ||
          issuer.contains(lowerQuery) ||
          bank.contains(lowerQuery) ||
          check.amount.toString().contains(lowerQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isLandscape = mediaQuery.orientation == Orientation.landscape;
    final groupedChecks = groupChecksByMonthYear(filteredChecks);

    return BaseScreen(
      title: widget.screenTitle,
      body: Column(
        children: [
          _buildSearchAndFilter(theme),
          Expanded(
            child: isLoading
                ? _buildLoadingShimmer()
                : filteredChecks.isEmpty
                    ? _buildEmptyWidget()
                    : isLandscape
                        ? _buildLandscapeLayout(theme, groupedChecks)
                        : _buildPortraitLayout(theme, groupedChecks),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter(ThemeData theme) {
    final filters = [
      {'status': null, 'label': 'filterAll'.tr()},
      {'status': CheckStatus.pending, 'label': 'filterPending'.tr()},
      {'status': CheckStatus.cleared, 'label': 'filterCleared'.tr()},
      {'status': CheckStatus.bounced, 'label': 'filterBounced'.tr()},
    ];
    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_12),
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
            child: ChecksSearchField(
              controller: _searchController,
              hintText: 'searchHintText'.tr(),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              onClear: () {
                setState(() {
                  _searchController.clear();
                  _searchQuery = '';
                });
              },
            ),
          ),
          SizedBox(height: Sizes.height_10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
            child: ChecksFilterChips(
              filters: filters,
              selectedStatus: _selectedStatus,
              onSelected: (status) {
                setState(() {
                  _selectedStatus = status;
                });
                fetchChecks();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.only(bottom: Sizes.paddingAll_16),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 120,
                        height: 24,
                        color: Colors.white,
                      ),
                      Container(
                        width: 100,
                        height: 24,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  SizedBox(height: Sizes.height_16),
                  Container(
                    width: double.infinity,
                    height: 60,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPortraitLayout(
      ThemeData theme, Map<String, Map<String, dynamic>> groupedChecks) {
    return ListView.builder(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: groupedChecks.length,
      itemBuilder: (context, index) {
        final entry = groupedChecks.entries.elementAt(index);
        return _buildChecksGroupCard(theme, entry.key, entry.value);
      },
    );
  }

  Widget _buildLandscapeLayout(
      ThemeData theme, Map<String, Map<String, dynamic>> groupedChecks) {
    return GridView.builder(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: groupedChecks.length,
      itemBuilder: (context, index) {
        final entry = groupedChecks.entries.elementAt(index);
        return _buildChecksGroupCard(theme, entry.key, entry.value);
      },
    );
  }

  Future<void> updateCheckDueDate(int id, DateTime newDueDate) async {
    try {
      final response = await ApiClient.put(
        '${widget.apiEndpoint}/$id/due-date',
        {'due_date': dateFormatter.format(newDueDate)},
      );
      if (response.statusCode == 200) {
        fetchChecks();
      }
    } catch (e, s) {
      if (e is DioException) {
        ApiClient.logError(e, s);
      } else {
        ApiClient.logError(e, s);
      }
    }
  }

  Future<void> updateCheckStatus(int id, CheckStatus status) async {
    try {
      final response = await ApiClient.put(
        '${widget.apiEndpoint}/$id/status',
        {'status': status.code},
      );
      if (response.statusCode == 200) {
        fetchChecks();
      } else {
        // Handle error
      }
    } catch (_) {
      // Log or handle error
    }
  }

  void _showConfirmationDialog(CheckModel check, DateTime newDueDate) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('confirmDateUpdateTitle'.tr()),
        content: Text('confirmDateUpdateContent'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancelButton'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              updateCheckDueDate(check.id, newDueDate);
            },
            child: Text('confirmButton'.tr()),
          ),
        ],
      ),
    );
  }

  void _showStatusConfirmationDialog(CheckModel check, CheckStatus newStatus) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('confirmStatusUpdateTitle'.tr()),
        content:
            Text('confirmStatusUpdateContent'.tr(args: [newStatus.name.tr()])),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancelButton'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              updateCheckStatus(check.id, newStatus);
            },
            child: Text('confirmButton'.tr()),
          ),
        ],
      ),
    );
  }

  Map<String, Map<String, dynamic>> groupChecksByMonthYear(
      List<CheckModel> checks) {
    final Map<String, Map<String, dynamic>> groupedChecks = {};
    for (var check in checks) {
      final monthYear =
          '${check.dueDate!.year}-${check.dueDate!.month.toString().padLeft(2, '0')}';
      if (groupedChecks.containsKey(monthYear)) {
        groupedChecks[monthYear]!['checks'].add(check);
        groupedChecks[monthYear]!['totalAmount'] += check.amount;
      } else {
        groupedChecks[monthYear] = {
          'checks': [check],
          'totalAmount': check.amount,
        };
      }
    }
    return groupedChecks;
  }

  Widget _buildChecksGroupCard(
      ThemeData theme, String monthYear, Map<String, dynamic> groupData) {
    final checks = groupData['checks'] as List<CheckModel>;
    final totalAmount = groupData['totalAmount'];
    return ChecksGroupCard(
      groupTitle: 'monthLabel'.tr(args: [monthYear]),
      totalAmount: totalAmount,
      expansionList: _buildChecksList(theme, checks, _expandedChecks),
      totalForGroupLabel: 'totalForGroup'.tr(),
    );
  }

  Widget _buildChecksList(ThemeData theme, List<CheckModel> checks,
      Map<dynamic, bool> expandedList) {
    return ChecksExpansionList(
      checks: checks,
      expandedList: expandedList,
      onExpansionChanged: (panelIndex, isOpen) {
        setState(() {
          expandedList[checks[panelIndex].id] = isOpen;
        });
      },
      buildPanels: (context, checks, expandedList) =>
          checks.asMap().entries.map((entry) {
        final check = entry.value;
        final panel = CheckListItemPanel(
          check: check,
          isExpanded: expandedList[check.id] ?? false,
          onHeaderTap: () {
            setState(() {
              expandedList[check.id] = !(expandedList[check.id] ?? false);
            });
          },
          infoCard: _buildCheckInfo(theme, check),
          checkNumberLabel: 'checkNumberLabel'.tr(),
          amountLabel: 'amountLabel'.tr(),
          dueDateLabel: 'due_date'.tr(),
        );
        return panel.toExpansionPanel(context);
      }).toList(),
    );
  }

  bool _needsActionButton(CheckModel check) {
    return check.dueDate != null &&
        check.dueDate!.isBefore(DateTime.now().add(const Duration(days: 1))) &&
        check.status != CheckStatus.cleared;
  }

  Widget _buildCheckInfo(ThemeData theme, CheckModel check) {
    final bool showActionButtons =
        check.status == CheckStatus.pending && _needsActionButton(check);
    final bool showDueDateEditor = check.status == CheckStatus.pending;
    return CheckInfoCard(
      check: check,
      dueDateEditor: showDueDateEditor
          ? DueDateEditor(
              dueDate: check.dueDate!,
              isEditing: isEditingDateIndex == check.id,
              selectedDate: selectedDate,
              onEditPressed: () {
                setState(() {
                  if (isEditingDateIndex == check.id) {
                    isEditingDateIndex = null;
                  } else {
                    isEditingDateIndex = check.id;
                    selectedDate = check.dueDate;
                  }
                });
              },
              onDateChanged: (value) {
                setState(() {
                  selectedDate = value;
                });
              },
              onUpdateDate: () {
                if (selectedDate != null) {
                  if (selectedDate!.isBefore(DateTime.now())) {
                    _showConfirmationDialog(check, selectedDate!);
                  } else {
                    updateCheckDueDate(check.id, selectedDate!);
                  }
                }
              },
              dueDateLabel: 'due_date'.tr(),
              updateDateButtonLabel: 'updateDateButton'.tr(),
            )
          : null,
      actionButtons: showActionButtons
          ? CheckActionButtons(
              onClear: () =>
                  _showStatusConfirmationDialog(check, CheckStatus.cleared),
              onBounce: () =>
                  _showStatusConfirmationDialog(check, CheckStatus.bounced),
              clearLabel: 'clearButtonText'.tr(),
              bounceLabel: 'bounceButtonText'.tr(),
            )
          : null,
      customerLabel: 'customerLabel'.tr(),
      vendorLabel: 'vendorLabel'.tr(),
    );
  }

  Widget _buildEmptyWidget() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'noChecksAvailable'.tr(),
              style: TextStyle(
                fontSize: Sizes.textSize_16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Add translation keys for all new/updated UI strings
// In ar-SA.json and en-US.json
// Example keys: updateDateButton, clearButtonText, bounceButtonText, customerLabel, vendorLabel, searchHintText, filterPending, filterCleared, filterBounced, totalForGroup, confirmDateUpdateTitle, confirmDateUpdateContent, confirmButton, cancelButton, confirmStatusUpdateTitle, confirmStatusUpdateContent, noChecksAvailable, monthLabel, amountLabel, checkNumberLabel
