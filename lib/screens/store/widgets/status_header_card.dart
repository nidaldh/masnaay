import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/store_status.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';

class StatusHeaderCard extends StatelessWidget {
  const StatusHeaderCard({super.key});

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
              'currentStatus'.tr(),
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: Sizes.height_8),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_12,
                    vertical: Sizes.paddingAll_6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(storeStatus),
                    borderRadius: BorderRadius.circular(Sizes.radius_16),
                  ),
                  child: Text(
                    _getStatusText(storeStatus),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                if (store != null) ...[
                  Text(
                    'lastUpdated'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(StoreStatus status) {
    switch (status) {
      case StoreStatus.active:
        return Colors.green;
      case StoreStatus.pending:
        return Colors.orange;
      case StoreStatus.suspended:
        return Colors.red;
      case StoreStatus.overdue:
        return Colors.red;
    }
  }

  String _getStatusText(StoreStatus status) {
    switch (status) {
      case StoreStatus.active:
        return 'statusActive'.tr();
      case StoreStatus.pending:
        return 'statusPending'.tr();
      case StoreStatus.suspended:
        return 'statusSuspended'.tr();
      case StoreStatus.overdue:
        return 'statusOverdue'.tr();
    }
  }
}
