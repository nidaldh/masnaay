import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:easy_localization/easy_localization.dart';

class OfflineSalesIndicator extends StatelessWidget {
  const OfflineSalesIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<OfflineService>(
      builder: (context, offlineService, child) {
        final isOffline = !offlineService.connectivityService.isConnected;
        final isSyncing = offlineService.isSyncing;
        final hasPending = offlineService.hasPendingSync;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          color: isOffline
              ? Colors.red[700]
              : (isSyncing ? Colors.orange[700] : Colors.green[700]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isOffline
                        ? Icons.cloud_off
                        : (isSyncing ? Icons.sync : Icons.cloud_done),
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isOffline
                        ? tr('workingOffline')
                        : (isSyncing
                            ? tr('syncing')
                            : (hasPending
                                ? tr('syncFailed')
                                : tr('syncComplete'))),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!isOffline && !isSyncing && hasPending)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Tooltip(
                        message: tr('syncFailed'),
                        child: const Icon(Icons.error, color: Colors.yellow),
                      ),
                    ),
                ],
              ),
              if (isOffline || isSyncing || hasPending)
                TextButton(
                  onPressed: isOffline
                      ? null
                      : () async {
                          try {
                            await offlineService.forceSync();
                          } catch (_) {}
                        },
                  child: Text(
                    isOffline ? tr('workingOffline') : tr('lastSync'),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
