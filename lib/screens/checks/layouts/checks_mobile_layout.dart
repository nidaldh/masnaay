import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/screens/checks/utils/checks_utils.dart';
import 'package:mahaly/screens/checks/widgets/check_info_card.dart';
import 'package:mahaly/screens/checks/widgets/check_list_item_panel.dart';
import 'package:mahaly/screens/checks/widgets/checks_expansion_list.dart';
import 'package:mahaly/screens/checks/widgets/checks_group_card.dart';
import 'package:mahaly/screens/checks/widgets/checks_loading_shimmer.dart';
import 'package:mahaly/screens/checks/widgets/due_date_editor.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/screens/checks/widgets/check_action_buttons.dart';
import 'package:mahaly/const/enums.dart';

class ChecksMobileLayout extends StatefulWidget {
  final List<CheckModel> checks;
  final Function(CheckModel, CheckStatus) onStatusUpdate;
  final Function(CheckModel, DateTime) onDateUpdate;
  final Function(int, DateTime) onUpdateCheckDueDate;
  final Function(int, CheckStatus) onUpdateCheckStatus;
  final Function(int) onToggleEdit;
  final int? isEditingDateIndex;
  final DateTime? selectedDate;
  final Map<String, Map<String, dynamic>> groupedChecks;
  final bool isLoading;
  final Widget searchAndFilterSection;
  final Widget emptyStateWidget;

  const ChecksMobileLayout({
    super.key,
    required this.checks,
    required this.onStatusUpdate,
    required this.onDateUpdate,
    required this.onUpdateCheckDueDate,
    required this.onUpdateCheckStatus,
    required this.onToggleEdit,
    this.isEditingDateIndex,
    this.selectedDate,
    required this.groupedChecks,
    required this.isLoading,
    required this.searchAndFilterSection,
    required this.emptyStateWidget,
  });

  @override
  State<ChecksMobileLayout> createState() => _ChecksMobileLayoutState();
}

class _ChecksMobileLayoutState extends State<ChecksMobileLayout> {
  // Local expansion state for grouped checks
  final Map<String, bool> _expandedChecks = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        widget.searchAndFilterSection,
        Expanded(
          child: widget.isLoading
              ? const ChecksLoadingShimmer()
              : widget.checks.isEmpty
                  ? widget.emptyStateWidget
                  : _buildChecksList(theme),
        ),
      ],
    );
  }

  Widget _buildChecksList(ThemeData theme) {
    return Builder(
      builder: (context) => ListView.builder(
        padding: ResponsiveUtils.getPaddingForScreenType(context),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: widget.groupedChecks.length,
        itemBuilder: (context, index) {
          final entry = widget.groupedChecks.entries.elementAt(index);
          return _buildChecksGroupCard(theme, entry.key, entry.value);
        },
      ),
    );
  }

  Widget _buildChecksGroupCard(
    ThemeData theme,
    String monthYear,
    Map<String, dynamic> groupData,
  ) {
    final checks = groupData['checks'] as List<CheckModel>;
    final totalAmount = groupData['totalAmount'];

    return ChecksGroupCard(
      groupTitle: 'monthLabel'.tr(args: [monthYear]),
      totalAmount: totalAmount,
      expansionList: _buildChecksExpansionList(theme, checks, monthYear),
      totalForGroupLabel: 'total'.tr(),
    );
  }

  Widget _buildChecksExpansionList(
      ThemeData theme, List<CheckModel> checks, String groupKey) {
    return ChecksExpansionList(
      checks: checks,
      expandedList: _expandedChecks,
      onExpansionChanged: (panelIndex, isOpen) {
        setState(() {
          final check = checks[panelIndex];
          final uniqueKey = '${check.id}_$groupKey';
          _expandedChecks[uniqueKey] = isOpen;
        });
      },
      buildPanels: (context, checks, expandedList) =>
          checks.asMap().entries.map((entry) {
        final check = entry.value;
        // Create a unique key for this check within this specific group
        final uniqueKey = '${check.id}_$groupKey';
        final panel = CheckListItemPanel(
          check: check,
          isExpanded: _expandedChecks[uniqueKey] ?? false,
          onHeaderTap: () {
            setState(() {
              _expandedChecks[uniqueKey] =
                  !(_expandedChecks[uniqueKey] ?? false);
            });
          },
          infoCard: _buildCheckInfo(theme, check),
          checkNumberLabel: 'checkNumber'.tr(),
          amountLabel: 'amount'.tr(),
          dueDateLabel: 'dueDate'.tr(),
        );
        return panel.toExpansionPanel(context);
      }).toList(),
    );
  }

  Widget _buildCheckInfo(ThemeData theme, CheckModel check) {
    final bool showActionButtons = ChecksUtils.needsActionButton(check);
    final bool showDueDateEditor = check.status == CheckStatus.pending;

    return CheckInfoCard(
      check: check,
      dueDateEditor: showDueDateEditor && check.dueDate != null
          ? DueDateEditor(
              dueDate: check.dueDate!,
              isEditing: widget.isEditingDateIndex == check.id,
              selectedDate: widget.selectedDate ?? check.dueDate!,
              onEditPressed: () {
                widget.onToggleEdit(check.id);
              },
              onDateChanged: (value) {
                if (value == null) return;
                widget.onDateUpdate(check, value);
              },
              onUpdateDate: () {
                if (widget.selectedDate != null) {
                  widget.onUpdateCheckDueDate(check.id, widget.selectedDate!);
                }
              },
              dueDateLabel: 'dueDate'.tr(),
              updateDateButtonLabel: 'updateDateButton'.tr(),
              checkStatus: check.status,
            )
          : null,
      actionButtons: showActionButtons
          ? CheckActionButtons(
              onClear: () => widget.onStatusUpdate(check, CheckStatus.cleared),
              onBounce: () => widget.onStatusUpdate(check, CheckStatus.bounced),
              clearLabel: 'clearButtonText'.tr(),
              bounceLabel: 'bounceButtonText'.tr(),
            )
          : null,
    );
  }
}
