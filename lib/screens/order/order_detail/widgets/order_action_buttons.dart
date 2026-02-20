import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/share_order_util.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';

/// A reusable order action buttons widget.
///
/// This widget displays action buttons for orders (edit, print, delete)
/// with responsive layouts for mobile and desktop.
class OrderActionButtons extends StatelessWidget {
  /// The order details for the actions
  final OrderModel orderDetails;

  /// The order ID for delete action
  final dynamic orderId;

  /// Whether this is for mobile layout (affects button layout)
  final bool isMobile;

  /// Callback for delete confirmation dialog
  final Function(dynamic) showDeleteConfirmDialog;

  const OrderActionButtons({
    super.key,
    required this.orderDetails,
    required this.orderId,
    required this.showDeleteConfirmDialog,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    if (isMobile) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
              ),
              onPressed: () {
                navigateTo(AppPaths.editOrder, extra: orderDetails);
              },
              icon: Icon(Icons.edit),
              label: Text(
                'editOrder'.tr(),
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: colorScheme.onPrimary),
              ),
            ),
          ),
          SizedBox(height: Sizes.height_12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding:
                        EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
                    side: BorderSide(color: colorScheme.outline),
                  ),
                  onPressed: () async {
                    await OrderShareUtil.shareOrder(orderDetails);
                    successSnackBar(context, 'orderShareProcessing'.tr());
                  },
                  icon: Icon(Icons.share),
                  label: Text(
                    'share'.tr(),
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: colorScheme.primary),
                  ),
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding:
                        EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
                    side: BorderSide(color: colorScheme.outline),
                  ),
                  onPressed: () async {
                    await OrderShareUtil.printOrder(orderDetails);
                    successSnackBar(context, 'invoiceBeingPrinted'.tr());
                  },
                  icon: Icon(Icons.print),
                  label: Text(
                    'print'.tr(),
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: colorScheme.primary),
                  ),
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding:
                        EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
                    side: BorderSide(color: colorScheme.outline),
                  ),
                  onPressed: () async {
                    await OrderShareUtil.printSmallOrder(orderDetails);
                    successSnackBar(context, 'invoiceBeingPrinted'.tr());
                  },
                  icon: Icon(Icons.receipt_long),
                  label: Text(
                    'printSmallInvoice'.tr(),
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: colorScheme.primary),
                  ),
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding:
                        EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
                    foregroundColor: colorScheme.error,
                    side: BorderSide(color: colorScheme.error),
                  ),
                  onPressed: () => showDeleteConfirmDialog(orderId),
                  icon: Icon(Icons.delete),
                  label: Text(
                    'delete'.tr(),
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: colorScheme.error),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    } else {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
              ),
              onPressed: () {
                navigateTo(AppPaths.editOrder, extra: orderDetails);
              },
              icon: Icon(Icons.edit),
              label: Text(
                'editOrder'.tr(),
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: colorScheme.onPrimary),
              ),
            ),
          ),
          SizedBox(width: Sizes.width_12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_16,
                horizontal: Sizes.paddingAll_24,
              ),
              side: BorderSide(color: colorScheme.outline),
            ),
            onPressed: () async {
              await OrderShareUtil.shareOrder(orderDetails);
              successSnackBar(context, 'orderShareProcessing'.tr());
            },
            icon: Icon(Icons.share),
            label: Text(
              'share'.tr(),
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: colorScheme.primary),
            ),
          ),
          SizedBox(width: Sizes.width_12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_16,
                horizontal: Sizes.paddingAll_24,
              ),
              side: BorderSide(color: colorScheme.outline),
            ),
            onPressed: () async {
              await OrderShareUtil.printOrder(orderDetails);
              successSnackBar(context, 'invoiceBeingPrinted'.tr());
            },
            icon: Icon(Icons.print),
            label: Text(
              'print'.tr(),
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: colorScheme.primary),
            ),
          ),
          SizedBox(width: Sizes.width_12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_16,
                horizontal: Sizes.paddingAll_24,
              ),
              side: BorderSide(color: colorScheme.outline),
            ),
            onPressed: () async {
              await OrderShareUtil.printSmallOrder(orderDetails);
              successSnackBar(context, 'invoiceBeingPrinted'.tr());
            },
            icon: Icon(Icons.receipt_long),
            label: Text(
              'printSmallInvoice'.tr(),
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: colorScheme.primary),
            ),
          ),
          SizedBox(width: Sizes.width_12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_16,
                horizontal: Sizes.paddingAll_24,
              ),
              foregroundColor: colorScheme.error,
              side: BorderSide(color: colorScheme.error),
            ),
            onPressed: () => showDeleteConfirmDialog(orderId),
            icon: Icon(Icons.delete),
            label: Text(
              'delete'.tr(),
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: colorScheme.error),
            ),
          ),
        ],
      );
    }
  }
}
