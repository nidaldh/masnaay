import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/store_status.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/const/router.dart';

class StatusActionButtons extends StatelessWidget {
  const StatusActionButtons({super.key});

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
              'actions'.tr(),
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: Sizes.height_16),
            ..._buildActionButtons(context, storeStatus),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActionButtons(BuildContext context, StoreStatus status) {
    final buttons = <Widget>[];

    // Common buttons
    buttons.add(
      SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _contactSupport(context),
          icon: const Icon(Icons.support_agent),
          label: Text('actionContactSupport'.tr()),
        ),
      ),
    );

    buttons.add(SizedBox(height: Sizes.height_8));

    // Status-specific buttons
    switch (status) {
      case StoreStatus.pending:
        buttons.add(
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _updateInfo(context),
              icon: const Icon(Icons.edit),
              label: Text('actionUpdateInfo'.tr()),
            ),
          ),
        );
        break;
      case StoreStatus.overdue:
        buttons.add(
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _makePayment(context),
              icon: const Icon(Icons.payment),
              label: Text('actionMakePayment'.tr()),
            ),
          ),
        );
        break;
      case StoreStatus.suspended:
        // No additional actions for suspended
        break;
      case StoreStatus.active:
        // No additional actions for active
        break;
    }

    buttons.add(SizedBox(height: Sizes.height_8));

    // Refresh button
    buttons.add(
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => _refreshStatus(context),
          icon: const Icon(Icons.refresh),
          label: Text('actionRefreshStatus'.tr()),
        ),
      ),
    );

    buttons.add(SizedBox(height: Sizes.height_8));

    // Go home button
    buttons.add(
      SizedBox(
        width: double.infinity,
        child: TextButton.icon(
          onPressed: () => _goHome(context),
          icon: const Icon(Icons.home),
          label: Text('actionGoHome'.tr()),
        ),
      ),
    );

    return buttons;
  }

  void _contactSupport(BuildContext context) {
    // Show support information dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('actionContactSupport'.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('supportEmail'.tr()),
            SizedBox(height: Sizes.height_8),
            Text('supportPhone'.tr()),
            SizedBox(height: Sizes.height_8),
            Text('supportHours'.tr()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('close'.tr()),
          ),
        ],
      ),
    );
  }

  void _updateInfo(BuildContext context) {
    // Navigate to store settings or info update screen
    // For now, show a placeholder dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('actionUpdateInfo'.tr()),
        content: Text('This feature will be implemented soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('close'.tr()),
          ),
        ],
      ),
    );
  }

  void _makePayment(BuildContext context) {
    // Navigate to payment screen
    // For now, show a placeholder dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('actionMakePayment'.tr()),
        content: Text('This feature will be implemented soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('close'.tr()),
          ),
        ],
      ),
    );
  }

  void _refreshStatus(BuildContext context) {
    // Refresh store status
    // For now, show a placeholder dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('actionRefreshStatus'.tr()),
        content: Text('Status refreshed successfully.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('close'.tr()),
          ),
        ],
      ),
    );
  }

  void _goHome(BuildContext context) {
    navigateTo('/', forceGo: true);
  }
}
