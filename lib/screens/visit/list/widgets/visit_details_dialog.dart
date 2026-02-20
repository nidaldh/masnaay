import 'package:flutter/material.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class VisitDetailsDialog extends StatelessWidget {
  final VisitModel visit;

  const VisitDetailsDialog({
    super.key,
    required this.visit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_20),
              decoration: BoxDecoration(
                color: colors.primaryContainer.withOpacity(0.1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(Sizes.radius_16),
                  topRight: Radius.circular(Sizes.radius_16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.event_note_outlined,
                    color: colors.primary,
                    size: Sizes.iconSize_24,
                  ),
                  SizedBox(width: Sizes.width_12),
                  Expanded(
                    child: Text(
                      'visitDetails'.tr(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(Sizes.paddingAll_20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Contact Information
                    _buildSection(
                      context,
                      'contactInformation'.tr(),
                      Icons.person_outline,
                      [
                        _buildDetailRow(
                          context,
                          'contactName'.tr(),
                          visit.contactName ?? visit.userName ?? 'unknown'.tr(),
                        ),
                      ],
                    ),

                    SizedBox(height: Sizes.height_20),

                    // Visit Information
                    _buildSection(
                      context,
                      'visitInformation'.tr(),
                      Icons.event_outlined,
                      [
                        _buildDetailRow(
                          context,
                          'visitDate'.tr(),
                          visit.getFormattedVisitDate(),
                        ),
                      ],
                    ),

                    SizedBox(height: Sizes.height_20),

                    // Notes
                    if (visit.notes != null && visit.notes!.isNotEmpty)
                      _buildSection(
                        context,
                        'notes'.tr(),
                        Icons.note_outlined,
                        [
                          _buildDetailRow(
                            context,
                            'description'.tr(),
                            visit.notes!,
                            isMultiline: true,
                          ),
                        ],
                      ),

                    SizedBox(height: Sizes.height_20),

                    // Additional Information
                    _buildSection(
                      context,
                      'additionalInformation'.tr(),
                      Icons.info_outline,
                      [
                        _buildDetailRow(
                          context,
                          'createdAt'.tr(),
                          visit.getFormattedCreatedDate() ??
                              visit.getFormattedVisitDate(),
                        ),
                        _buildDetailRow(
                          context,
                          'createdBy'.tr(),
                          visit.userName ?? 'system'.tr(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Footer
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        border: Border.all(
          color: colors.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: Sizes.iconSize_20,
                color: colors.primary,
              ),
              SizedBox(width: Sizes.width_8),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value, {
    bool isMultiline = false,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: Sizes.height_8),
      child: Row(
        crossAxisAlignment:
            isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurface,
              ),
              maxLines: isMultiline ? null : 1,
              overflow: isMultiline ? null : TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
