import 'package:flutter/material.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class DeleteVisitConfirmationDialog extends StatelessWidget {
  final VisitModel visit;
  final VoidCallback onConfirm;

  const DeleteVisitConfirmationDialog({
    super.key,
    required this.visit,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      title: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: colors.error,
            size: Sizes.iconSize_24,
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Text(
              'deleteVisit'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'confirmDeleteVisit'.tr(),
            style: theme.textTheme.bodyLarge,
          ),
          SizedBox(height: Sizes.height_16),

          // Visit details
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withOpacity(0.3),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
              border: Border.all(
                color: colors.outline.withOpacity(0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'visitDetails'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),
                SizedBox(height: Sizes.height_8),
                Text(
                  '${'contact'.tr()}: ${visit.contactName ?? visit.userName ?? 'unknown'.tr()}',
                  style: theme.textTheme.bodyMedium,
                ),
                SizedBox(height: Sizes.height_4),
                Text(
                  '${'visitDate'.tr()}: ${visit.getFormattedVisitDate()}',
                  style: theme.textTheme.bodyMedium,
                ),
                if (visit.notes != null && visit.notes!.isNotEmpty) ...[
                  SizedBox(height: Sizes.height_4),
                  Text(
                    '${'notes'.tr()}: ${visit.notes}',
                    style: theme.textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'cancel'.tr(),
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          child: Text('delete'.tr()),
        ),
      ],
    );
  }
}

class DeleteMultipleVisitsConfirmationDialog extends StatelessWidget {
  final List<VisitModel> visits;
  final VoidCallback onConfirm;

  const DeleteMultipleVisitsConfirmationDialog({
    super.key,
    required this.visits,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      title: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: colors.error,
            size: Sizes.iconSize_24,
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Text(
              'deleteSelectedVisits'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'confirmDeleteVisits'.tr(args: [visits.length.toString()]),
            style: theme.textTheme.bodyLarge,
          ),
          SizedBox(height: Sizes.height_16),

          // Visits preview
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withOpacity(0.3),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
              border: Border.all(
                color: colors.outline.withOpacity(0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'selectedVisits'.tr(args: [visits.length.toString()]),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),
                SizedBox(height: Sizes.height_8),
                ...visits.take(3).map((visit) => Padding(
                      padding: EdgeInsets.only(bottom: Sizes.height_4),
                      child: Text(
                        '• ${visit.contactName ?? visit.userName ?? 'unknown'.tr()} - ${visit.getFormattedVisitDate()}',
                        style: theme.textTheme.bodySmall,
                      ),
                    )),
                if (visits.length > 3)
                  Text(
                    'and ${visits.length - 3} more...'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'cancel'.tr(),
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          child: Text('delete'.tr()),
        ),
      ],
    );
  }
}
