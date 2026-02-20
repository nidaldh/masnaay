import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/screens/checks/utils/checks_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/const/enums.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/screens/checks/widgets/check_date_edit_dialog.dart';
import 'package:mahaly/models/check_model.dart';

class DueDateEditor extends StatelessWidget {
  final DateTime dueDate;
  final bool isEditing;
  final DateTime? selectedDate;
  final VoidCallback onEditPressed;
  final ValueChanged<DateTime?> onDateChanged;
  final VoidCallback onUpdateDate;
  final String dueDateLabel;
  final String updateDateButtonLabel;
  final CheckStatus checkStatus;
  final bool allowDateEditing;

  const DueDateEditor({
    super.key,
    required this.dueDate,
    required this.isEditing,
    required this.selectedDate,
    required this.onEditPressed,
    required this.onDateChanged,
    required this.onUpdateDate,
    required this.dueDateLabel,
    required this.updateDateButtonLabel,
    required this.checkStatus,
    this.allowDateEditing = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool canEdit =
        allowDateEditing && ChecksUtils.canEditForStatus(checkStatus);
    final bool isPending = checkStatus == CheckStatus.pending;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$dueDateLabel: ${dueDate.toLocal().toString().split(' ')[0]}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (canEdit) ...[
              IconButton(
                icon: Icon(
                  isPending
                      ? Icons.edit_calendar
                      : (isEditing ? Icons.close : Icons.edit),
                  color: theme.colorScheme.primary,
                  size: Sizes.iconSize_20,
                ),
                onPressed: () {
                  if (isPending) {
                    _showDateEditDialog(context);
                  } else {
                    onEditPressed();
                  }
                },
                tooltip: isPending
                    ? 'editStableCheckDate'.tr()
                    : (isEditing ? 'cancel'.tr() : 'edit'.tr()),
              ),
            ],
          ],
        ),
        if (isEditing && canEdit && !isPending) ...[
          SizedBox(height: Sizes.height_8),
          DateDropdowns(
            selectedDate: selectedDate,
            onDateChanged: onDateChanged,
            yearsInFuture: ChecksUtils.getYearsInFutureForStatus(checkStatus),
            title: 'selectNewDueDate'.tr(),
          ),
          SizedBox(height: Sizes.height_12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onUpdateDate,
                  icon: Icon(Icons.update, size: Sizes.iconSize_18),
                  label: Text(updateDateButtonLabel),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                  ),
                ),
              ),
              SizedBox(width: Sizes.width_8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEditPressed,
                  icon: Icon(Icons.close, size: Sizes.iconSize_18),
                  label: Text('cancel'.tr()),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        if (!canEdit && checkStatus != CheckStatus.pending) ...[
          SizedBox(height: Sizes.height_4),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_8,
              vertical: Sizes.paddingAll_4,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(Sizes.radius_8),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline,
                  size: Sizes.iconSize_16,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                SizedBox(width: Sizes.width_4),
                Text(
                  _getStatusMessage(checkStatus),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _getStatusMessage(CheckStatus status) {
    switch (status) {
      case CheckStatus.cleared:
        return 'dateEditingClearedCheckInfo'.tr();
      case CheckStatus.bounced:
        return 'dateEditingBouncedCheckInfo'.tr();
      case CheckStatus.cancelled:
        return 'dateEditingCancelledCheckInfo'.tr();
      default:
        return '';
    }
  }

  void _showDateEditDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CheckDateEditDialog(
        check: CheckModel(
          id: 0,
          checkNumber: '',
          type: CheckType.receivable,
          amount: 0,
          dueDate: dueDate,
          status: checkStatus,
          issuerName: '',
          bank: null,
        ),
        onDateUpdate: (newDate) async {
          // Update the selected date and trigger update
          onDateChanged(newDate);
          onUpdateDate();
        },
      ),
    );
  }
}
