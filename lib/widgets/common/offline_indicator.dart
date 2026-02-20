import 'package:flutter/material.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';
import 'package:easy_localization/easy_localization.dart';

class OfflineIndicator extends StatelessWidget {
  final OfflineService offlineService;
  final double? syncProgress;
  final DateTime? lastSync;

  const OfflineIndicator({
    super.key,
    required this.offlineService,
    this.syncProgress,
    this.lastSync,
  });

  @override
  Widget build(BuildContext context) {
    // Don't show indicator if offline features are disabled
    if (!OfflineFeatureHelper.shouldShowOfflineIndicators()) {
      return const SizedBox.shrink();
    }

    final isOffline = !offlineService.connectivityService.isConnected;
    final isSyncing = offlineService.isSyncing;
    final lastSyncText = lastSync != null
        ? '${'lastSync'.tr()}: ${TimeOfDay.fromDateTime(lastSync!).format(context)}'
        : '';

    return Material(
      color: Colors.transparent,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOffline ? Icons.cloud_off : Icons.cloud_done,
            color: isOffline ? Colors.red : Colors.green,
            semanticLabel:
                isOffline ? 'workingOffline'.tr() : 'syncComplete'.tr(),
          ),
          const SizedBox(width: 8),
          Text(
            isOffline
                ? 'workingOffline'.tr()
                : (isSyncing ? 'syncing'.tr() : 'syncComplete'.tr()),
            style: TextStyle(
              color: isOffline ? Colors.red : Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (isSyncing) ...[
            const SizedBox(width: 8),
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                value: syncProgress,
                strokeWidth: 2,
                color: Colors.orange,
              ),
            ),
          ],
          if (lastSyncText.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              lastSyncText,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
