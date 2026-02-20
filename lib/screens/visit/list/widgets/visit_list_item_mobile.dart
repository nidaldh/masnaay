import 'package:flutter/material.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/visit_deletion_helper.dart';
import 'package:mahaly/screens/visit/list/widgets/visit_details_dialog.dart';
import 'package:easy_localization/easy_localization.dart';

class VisitListItemMobile extends StatelessWidget {
  final VisitModel visit;
  final VoidCallback onTap;
  final VoidCallback? onDeleted;

  const VisitListItemMobile({
    super.key,
    required this.visit,
    required this.onTap,
    this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      child: InkWell(
        onTap: () => _showVisitDetailsDialog(context, visit),
        borderRadius: BorderRadius.circular(Sizes.radius_16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Sizes.radius_16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.surface,
                colors.surface.withValues(alpha: 80),
              ],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with contact info and date
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Contact info and date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            visit.contactName ?? 'unknownContact'.tr(),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: Sizes.height_4),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: Sizes.iconSize_14,
                                color: colors.primary,
                              ),
                              SizedBox(width: Sizes.width_4),
                              Text(
                                dateFormatter.format(visit.visitDate),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          if (visit.userName != null &&
                              visit.userName!.isNotEmpty) ...[
                            SizedBox(height: Sizes.height_4),
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  size: Sizes.iconSize_14,
                                  color: colors.onSurfaceVariant,
                                ),
                                SizedBox(width: Sizes.width_4),
                                Text(
                                  visit.userName!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Action button
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') {
                          VisitDeletionHelper.showDeleteConfirmation(
                            context,
                            visit,
                            onDeleted: onDeleted,
                          );
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: colors.error,
                                size: Sizes.iconSize_18,
                              ),
                              SizedBox(width: Sizes.width_8),
                              Text(
                                'delete'.tr(),
                                style: TextStyle(color: colors.error),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: Container(
                        padding: EdgeInsets.all(Sizes.paddingAll_8),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest.withAlpha(30),
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                        child: Icon(
                          Icons.more_vert,
                          color: colors.onSurfaceVariant,
                          size: Sizes.iconSize_20,
                        ),
                      ),
                    ),
                  ],
                ),

                // Notes section
                if (visit.notes != null && visit.notes!.isNotEmpty) ...[
                  SizedBox(height: Sizes.height_16),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(Sizes.paddingAll_12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withAlpha(30),
                      borderRadius: BorderRadius.circular(Sizes.radius_12),
                      border: Border.all(
                        color: colors.outline.withValues(alpha: 20),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.note_outlined,
                              size: Sizes.iconSize_16,
                              color: colors.primary,
                            ),
                            SizedBox(width: Sizes.width_8),
                            Text(
                              'notes'.tr(),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          visit.notes!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.4,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: Sizes.height_16),
              ],
            ),
          ),
        ),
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
