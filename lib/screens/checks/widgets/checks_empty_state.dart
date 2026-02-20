import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';

class ChecksEmptyState extends StatelessWidget {
  final String? customMessage;
  final VoidCallback? onRefresh;
  final bool showAddButton;
  final bool showRefreshButton;

  const ChecksEmptyState({
    super.key,
    this.customMessage,
    this.onRefresh,
    this.showAddButton = true,
    this.showRefreshButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Empty state illustration
            Icon(
              Icons.receipt_long_outlined,
              size: 80,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),

            SizedBox(height: Sizes.height_24),

            // Title
            Text(
              'noChecksAvailable'.tr(),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: Sizes.height_12),
            if (showRefreshButton)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showRefreshButton) ...[
                    ElevatedButton.icon(
                      onPressed: onRefresh,
                      icon: const Icon(Icons.refresh),
                      label: Text('refresh'.tr()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.surface,
                        foregroundColor: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(width: Sizes.width_16),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}
