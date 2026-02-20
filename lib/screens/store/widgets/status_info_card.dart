import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/store_status.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';

class StatusInfoCard extends StatelessWidget {
  const StatusInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = UserManager.store;
    final storeStatus = store?.status ?? StoreStatus.pending;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getStatusTitle(storeStatus),
              style: theme.textTheme.titleLarge,
            ),
            SizedBox(height: Sizes.height_12),
            Text(
              _getStatusMessage(storeStatus),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(
    BuildContext context,
    String title,
    String message,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: Sizes.iconSize_20,
          ),
          SizedBox(width: Sizes.width_8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: Sizes.height_4),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusTitle(StoreStatus status) {
    switch (status) {
      case StoreStatus.active:
        return 'statusActive'.tr();
      case StoreStatus.pending:
        return 'pendingTitle'.tr();
      case StoreStatus.suspended:
        return 'suspendedTitle'.tr();
      case StoreStatus.overdue:
        return 'overdueTitle'.tr();
    }
  }

  String _getStatusMessage(StoreStatus status) {
    switch (status) {
      case StoreStatus.active:
        return 'Your store is active and fully operational.';
      case StoreStatus.pending:
        return 'pendingMessage'.tr();
      case StoreStatus.suspended:
        return 'suspendedMessage'.tr();
      case StoreStatus.overdue:
        return 'overdueMessage'.tr();
    }
  }
}
