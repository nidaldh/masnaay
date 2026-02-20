import 'package:flutter/material.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/screens/expenses/components/expense_list_components.dart';
import 'package:mahaly/screens/visit/list/widgets/visit_details_dialog.dart';
import 'package:mahaly/utils/visit_deletion_helper.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class VisitTableView extends StatelessWidget {
  final List<VisitModel> visits;
  final Set<VisitModel> selectedVisits;
  final Function(Set<VisitModel>) onSelectionChanged;
  final VoidCallback? onDeleted;

  const VisitTableView({
    super.key,
    required this.visits,
    required this.selectedVisits,
    required this.onSelectionChanged,
    this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (visits.isEmpty) {
      return EmptyStateWidget();
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(
          color: colors.outline.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Table header
          _buildTableHeader(context),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: ListView.builder(
              itemCount: visits.length,
              itemBuilder: (context, index) {
                final visit = visits[index];
                final isSelected = selectedVisits.contains(visit);
                return _buildTableRow(context, visit, isSelected);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(
            color: colors.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'contact'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),

          // Visit date column
          Expanded(
            flex: 2,
            child: Text(
              'visitDate'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),

          // Notes column
          Expanded(
            flex: 3,
            child: Text(
              'notes'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),

          // Actions column
          SizedBox(
            width: Sizes.size_100,
            child: Text(
              'actions'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(
      BuildContext context, VisitModel visit, bool isSelected) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: isSelected ? colors.primary.withOpacity(0.1) : colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.outline.withOpacity(0.1),
          ),
        ),
      ),
      child: Row(
        children: [
          // Contact info
          Expanded(
            flex: 3,
            child: Text(
              visit.contactName ?? visit.userName ?? 'unknown'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Visit date
          Expanded(
            flex: 2,
            child: Text(
              visit.getFormattedVisitDate(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // Notes
          Expanded(
            flex: 3,
            child: Text(
              visit.notes ?? '-',
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: visit.notes != null ? FontStyle.italic : null,
                color: visit.notes != null
                    ? colors.onSurfaceVariant
                    : colors.onSurfaceVariant.withOpacity(0.5),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Actions
          SizedBox(
            width: Sizes.size_100,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _showVisitDetailsDialog(context, visit),
                  icon: Icon(
                    Icons.visibility,
                    size: Sizes.iconSize_16,
                  ),
                  tooltip: 'view'.tr(),
                ),
                IconButton(
                  onPressed: () => VisitDeletionHelper.showDeleteConfirmation(
                    context,
                    visit,
                    onDeleted: onDeleted,
                  ),
                  icon: Icon(
                    Icons.delete_outline,
                    size: Sizes.iconSize_16,
                    color: colors.error,
                  ),
                  tooltip: 'delete'.tr(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showVisitDetailsDialog(BuildContext context, VisitModel visit) {
    showDialog(
      context: context,
      builder: (context) => VisitDetailsDialog(visit: visit),
    );
  }
}
