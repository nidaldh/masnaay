import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/screens/checks/utils/checks_utils.dart';
import 'package:mahaly/screens/checks/widgets/check_date_edit_dialog.dart';
import 'package:mahaly/screens/checks/widgets/check_status_chip.dart';
import 'package:mahaly/screens/checks/widgets/checks_loading_shimmer.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/const/enums.dart';

class ChecksDesktopLayout extends StatelessWidget {
  final List<CheckModel> checks;
  final Function(CheckModel, CheckStatus) onStatusUpdate;
  final Function(CheckModel, DateTime) onDateUpdate;
  final Function(int, DateTime) onUpdateCheckDueDate;
  final Function(int, CheckStatus) onUpdateCheckStatus;
  final int? isEditingDateIndex;
  final DateTime? selectedDate;
  final Map<String, Map<String, dynamic>> groupedChecks;
  final bool isLoading;
  final Widget searchAndFilterSection;
  final Widget emptyStateWidget;

  const ChecksDesktopLayout({
    super.key,
    required this.checks,
    required this.onStatusUpdate,
    required this.onDateUpdate,
    required this.onUpdateCheckDueDate,
    required this.onUpdateCheckStatus,
    this.isEditingDateIndex,
    this.selectedDate,
    required this.groupedChecks,
    required this.isLoading,
    required this.searchAndFilterSection,
    required this.emptyStateWidget,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        searchAndFilterSection,
        if (!isLoading && groupedChecks.isNotEmpty) _buildSummary(theme),
        Expanded(
          child: isLoading
              ? const ChecksLoadingShimmer(isDesktop: true)
              : checks.isEmpty
                  ? emptyStateWidget
                  : _buildMonthlyTables(theme, context),
        ),
      ],
    );
  }

  Widget _buildSummary(ThemeData theme) {
    // Calculate overall statistics
    final Map<CheckStatus, num> totalStatusBreakdown = {};
    final Map<CheckStatus, int> totalStatusCounts = {};

    for (final entry in groupedChecks.values) {
      final checks = entry['checks'] as List<CheckModel>;
      for (final check in checks) {
        totalStatusBreakdown[check.status] =
            (totalStatusBreakdown[check.status] ?? 0) + check.amount;
        totalStatusCounts[check.status] =
            (totalStatusCounts[check.status] ?? 0) + 1;
      }
    }

    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_12),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'statistics'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: Sizes.height_12),
          Row(
            children: [
              Expanded(
                child: _buildStatusSummaryItem(
                  theme,
                  icon: Icons.pending_outlined,
                  label: 'filterPending'.tr(),
                  count: totalStatusCounts[CheckStatus.pending] ?? 0,
                  amount: totalStatusBreakdown[CheckStatus.pending] ?? 0,
                  color: Colors.orange,
                ),
              ),
              SizedBox(width: Sizes.width_16),
              Expanded(
                child: _buildStatusSummaryItem(
                  theme,
                  icon: Icons.check_circle_outline,
                  label: 'filterCleared'.tr(),
                  count: totalStatusCounts[CheckStatus.cleared] ?? 0,
                  amount: totalStatusBreakdown[CheckStatus.cleared] ?? 0,
                  color: Colors.green,
                ),
              ),
              SizedBox(width: Sizes.width_16),
              Expanded(
                child: _buildStatusSummaryItem(
                  theme,
                  icon: Icons.error_outline,
                  label: 'filterBounced'.tr(),
                  count: totalStatusCounts[CheckStatus.bounced] ?? 0,
                  amount: totalStatusBreakdown[CheckStatus.bounced] ?? 0,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSummaryItem(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required int count,
    required num amount,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: Sizes.iconSize_20),
              SizedBox(width: Sizes.width_8),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            '$count ${'checks'.tr()}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            numberFormatter.format(amount),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyTables(ThemeData theme, BuildContext context) {
    return SingleChildScrollView(
      padding: ResponsiveUtils.getPaddingForScreenType(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: groupedChecks.entries.map((entry) {
          final monthYear = entry.key;
          final groupData = entry.value;
          final monthChecks = groupData['checks'] as List<CheckModel>;
          final totalAmount = groupData['totalAmount'];

          return Container(
            margin: EdgeInsets.only(bottom: Sizes.paddingAll_24),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Month header with total
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(Sizes.radius_10),
                      topRight: Radius.circular(Sizes.radius_10),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'monthLabel'.tr(args: [monthYear]),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_12,
                          vertical: Sizes.paddingAll_6,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                        child: Text(
                          '${'total'.tr()}: ${numberFormatter.format(totalAmount)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Table content
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text('checkNumber'.tr())),
                      DataColumn(label: Text('amount'.tr())),
                      DataColumn(label: Text('dueDate'.tr())),
                      DataColumn(label: Text('bank'.tr())),
                      DataColumn(label: Text('checkSource'.tr())),
                      DataColumn(label: Text('paidToLabel'.tr())),
                      DataColumn(label: Text('receivedFromLabel'.tr())),
                      DataColumn(label: Text('status'.tr())),
                      DataColumn(label: Text('actions'.tr())),
                    ],
                    rows: monthChecks.map((check) {
                      return DataRow(
                        cells: [
                          DataCell(Text(check.checkNumber)),
                          DataCell(Text(numberFormatter.format(check.amount))),
                          DataCell(_buildDateCell(theme, check)),
                          DataCell(Text(check.bank?.nameAr ?? '-')),
                          DataCell(Text(check.issuerName ?? '-')),
                          DataCell(Text(check.paidTo?.name ?? '-')),
                          DataCell(Text(check.receivedFrom?.name ?? '-')),
                          DataCell(CheckStatusChip(status: check.status)),
                          DataCell(_buildActionButtons(theme, check)),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDateCell(ThemeData theme, CheckModel check) {
    final bool isStableCheck = check.status == CheckStatus.pending;

    return Builder(
      builder: (context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(check.dueDate?.toString().split(' ')[0] ?? '-'),
          if (isStableCheck) ...[
            SizedBox(width: Sizes.width_4),
            IconButton(
              icon: Icon(
                Icons.edit_calendar,
                size: Sizes.iconSize_16,
                color: theme.colorScheme.primary,
              ),
              onPressed: () => _showDateEditDialog(context, check),
              tooltip: 'editStableCheckDate'.tr(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons(ThemeData theme, CheckModel check) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ChecksUtils.needsActionButton(check)) ...[
          IconButton(
            icon: Icon(Icons.check, color: Colors.green),
            onPressed: () => onStatusUpdate(check, CheckStatus.cleared),
            tooltip: 'clearButtonText'.tr(),
          ),
          IconButton(
            icon: Icon(Icons.close, color: Colors.red),
            onPressed: () => onStatusUpdate(check, CheckStatus.bounced),
            tooltip: 'bounceButtonText'.tr(),
          ),
        ],
      ],
    );
  }

  void _showDateEditDialog(BuildContext context, CheckModel check) {
    showDialog(
      context: context,
      builder: (dialogContext) => CheckDateEditDialog(
        check: check,
        onDateUpdate: (newDate) async {
          await onUpdateCheckDueDate(check.id, newDate);
        },
      ),
    );
  }
}
