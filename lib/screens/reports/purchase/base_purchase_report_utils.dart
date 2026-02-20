import 'package:flutter/material.dart';
import 'package:mahaly/controllers/purchase_report_provider.dart';
import 'package:mahaly/models/purchase_order_model.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

abstract class BasePurchaseReportUtils {
  static void navigateToPurchaseOrderDetails(
      BuildContext context, PurchasesListItemModel purchase) {
    navigateTo(
      '/purchase/${purchase.id}',
    );
  }

  static Future<void> selectDateRange(
      BuildContext context, PurchaseReportProvider provider) async {
    DateTimeRange? pickedDateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
              onPrimary: Colors.white,
              surface: Theme.of(context).colorScheme.surface,
              onSurface: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickedDateRange != null) {
      provider.setDateRange(pickedDateRange);
      provider.fetchPurchases();
    }
  }

  static Widget buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long,
            size: Sizes.iconSize_40,
            color: theme.colorScheme.onSurface.withAlpha(40),
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'noPurchasesInPeriod'.tr(),
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(70),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildLoadingState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          SizedBox(height: Sizes.height_16),
          Text('loadingData'.tr(), style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }

  static Widget buildErrorState(
      BuildContext context, PurchaseReportProvider provider) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: Sizes.iconSize_40,
            color: theme.colorScheme.error,
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            provider.errorMessage,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.error),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_16),
          ElevatedButton.icon(
            onPressed: () => provider.fetchPurchases(),
            icon: const Icon(Icons.refresh),
            label: Text('retry'.tr()),
          ),
        ],
      ),
    );
  }
}
