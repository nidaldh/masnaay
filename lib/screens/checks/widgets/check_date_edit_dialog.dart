import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/screens/checks/utils/checks_utils.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/utils/sizes.dart';

class CheckDateEditDialog extends StatefulWidget {
  final CheckModel check;
  final Function(DateTime) onDateUpdate;

  const CheckDateEditDialog({
    super.key,
    required this.check,
    required this.onDateUpdate,
  });

  @override
  State<CheckDateEditDialog> createState() => _CheckDateEditDialogState();
}

class _CheckDateEditDialogState extends State<CheckDateEditDialog> {
  DateTime? selectedDate;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.check.dueDate;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(
        'stableCheckEditDialog'.tr(),
        style: theme.textTheme.titleLarge,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning message for stable checks
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: theme.colorScheme.onErrorContainer,
                    size: Sizes.iconSize_20,
                  ),
                  SizedBox(width: Sizes.width_8),
                  Expanded(
                    child: Text(
                      'stableCheckWarning'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: Sizes.height_16),

            // Current date display
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(Sizes.radius_8),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    color: theme.colorScheme.primary,
                    size: Sizes.iconSize_18,
                  ),
                  SizedBox(width: Sizes.width_8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'dueDate'.tr(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                        Text(
                          widget.check.dueDate?.toString().split(' ')[0] ?? '-',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: Sizes.height_16),

            // Date selection
            DateDropdowns(
              selectedDate: selectedDate,
              onDateChanged: (date) {
                setState(() {
                  selectedDate = date;
                });
              },
              title: 'selectNewDueDate'.tr(),
              yearsInFuture:
                  ChecksUtils.getYearsInFutureForStatus(widget.check.status),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isUpdating ? null : () => Navigator.of(context).pop(),
          child: Text('cancel'.tr()),
        ),
        ElevatedButton(
          onPressed: isUpdating || selectedDate == null ? null : _handleUpdate,
          child: isUpdating
              ? SizedBox(
                  width: Sizes.iconSize_16,
                  height: Sizes.iconSize_16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      theme.colorScheme.onPrimary,
                    ),
                  ),
                )
              : Text('confirm'.tr()),
        ),
      ],
    );
  }

  Future<void> _handleUpdate() async {
    if (selectedDate == null) return;

    setState(() {
      isUpdating = true;
    });

    try {
      await widget.onDateUpdate(selectedDate!);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('failedToLoadChecks'.tr()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }
}
