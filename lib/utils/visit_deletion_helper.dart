import 'package:flutter/material.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/providers/visit_provider.dart';
import 'package:mahaly/screens/visit/list/widgets/delete_visit_confirmation_dialog.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class VisitDeletionHelper {
  /// Shows the delete confirmation dialog for a single visit
  static void showDeleteConfirmation(
    BuildContext context,
    VisitModel visit, {
    VoidCallback? onDeleted,
  }) {
    showDialog(
      context: context,
      builder: (context) => DeleteVisitConfirmationDialog(
        visit: visit,
        onConfirm: () => _deleteVisit(context, visit, onDeleted: onDeleted),
      ),
    );
  }

  /// Shows the delete confirmation dialog for multiple visits
  static void showDeleteMultipleConfirmation(
    BuildContext context,
    List<VisitModel> visits, {
    VoidCallback? onDeleted,
  }) {
    showDialog(
      context: context,
      builder: (context) => DeleteMultipleVisitsConfirmationDialog(
        visits: visits,
        onConfirm: () =>
            _deleteMultipleVisits(context, visits, onDeleted: onDeleted),
      ),
    );
  }

  /// Deletes a single visit
  static Future<void> _deleteVisit(
    BuildContext context,
    VisitModel visit, {
    VoidCallback? onDeleted,
  }) async {
    final visitProvider = Provider.of<VisitProvider>(context, listen: false);

    try {
      final error = await visitProvider.deleteVisit(visit.id);
      if (error == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('visitDeletedSuccessfully'.tr()),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
          onDeleted?.call();
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.message ?? 'failedToDeleteVisit'.tr()),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('failedToDeleteVisit'.tr()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  /// Deletes multiple visits
  static Future<void> _deleteMultipleVisits(
    BuildContext context,
    List<VisitModel> visits, {
    VoidCallback? onDeleted,
  }) async {
    final visitProvider = Provider.of<VisitProvider>(context, listen: false);
    int successCount = 0;
    int failCount = 0;

    for (final visit in visits) {
      try {
        final error = await visitProvider.deleteVisit(visit.id);
        if (error == null) {
          successCount++;
        } else {
          failCount++;
        }
      } catch (e) {
        failCount++;
      }
    }

    if (context.mounted) {
      if (successCount > 0 && failCount == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('visitsDeletedSuccessfully'.tr()),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
        onDeleted?.call();
      } else if (successCount > 0 && failCount > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('partialVisitsDeleted'
                .tr(args: [successCount.toString(), failCount.toString()])),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
          ),
        );
        onDeleted?.call();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('failedToDeleteVisits'.tr()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  /// Directly deletes a visit without confirmation (for programmatic use)
  static Future<bool> deleteVisitDirectly(
    BuildContext context,
    VisitModel visit, {
    VoidCallback? onDeleted,
  }) async {
    final visitProvider = Provider.of<VisitProvider>(context, listen: false);

    try {
      final error = await visitProvider.deleteVisit(visit.id);
      if (error == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('visitDeletedSuccessfully'.tr()),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
          onDeleted?.call();
        }
        return true;
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.message ?? 'failedToDeleteVisit'.tr()),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return false;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('failedToDeleteVisit'.tr()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return false;
    }
  }
}
