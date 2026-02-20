import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:easy_localization/easy_localization.dart';

/// Common handler for order confirmation logic shared between Footer and OrderActionSection
class OrderConfirmationHandler {
  /// Validates and processes order based on the current state
  static Future<void> handleOrderConfirmation({
    required BuildContext context,
    required SalesProvider provider,
    PaymentState? paymentState,
    dynamic orderId,
    VoidCallback? onOrderProcessed,
  }) async {
    if (provider.validatePayment(
        validateProductOnly: true, isEdit: orderId != null)) {
      if (orderId != null) {
        await _showConfirmationDialog(context, provider, orderId);
        onOrderProcessed?.call();
      } else {
        if (paymentState != null) {
          await _processOrder(context, provider, paymentState);
          onOrderProcessed?.call();
        } else {
          final result = await _showConfirmationBottomSheet(context, provider);
          if (result) {
            onOrderProcessed?.call();
          }
        }
      }
    }
  }

  /// Checks if the order can be submitted based on current state
  static bool canSubmitOrder({
    required SalesProvider provider,
    PaymentState? paymentState,
    bool isLoading = false,
  }) {
    // Check if order has content (products or manual total)
    final hasContent = provider.hasProducts
        ? provider.selectedProducts.isNotEmpty
        : provider.totalController.text.isNotEmpty;

    if (!hasContent || isLoading) return false;

    // Check payment state requirements for contact selection
    if (paymentState != null &&
        (paymentState == PaymentState.partiallyPaid ||
            paymentState == PaymentState.notPaid) &&
        provider.selectedContact == null) {
      return false;
    }

    return true;
  }

  /// Shows confirmation dialog for editing orders
  static Future<void> _showConfirmationDialog(
    BuildContext context,
    SalesProvider provider,
    dynamic orderId,
  ) async {
    final colorScheme = Theme.of(context).colorScheme;

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('confirm_edits'.tr(),
              style: Theme.of(context).textTheme.titleLarge),
          content: Text('confirm_save_edits'.tr(),
              style: Theme.of(context).textTheme.bodyLarge),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_16)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'cancel'.tr(),
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: colorScheme.error),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await provider.editOrder(context, orderId);
                context.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primaryContainer,
                foregroundColor: colorScheme.onPrimaryContainer,
              ),
              child: Text('confirm'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: colorScheme.onPrimaryContainer)),
            ),
          ],
        );
      },
    );
  }

  /// Shows confirmation bottom sheet for new orders
  static Future<bool> _showConfirmationBottomSheet(
    BuildContext context,
    SalesProvider provider,
  ) async {
    return await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(Sizes.radius_24)),
          ),
          builder: (BuildContext context) {
            return ConfirmBottomSheet(
              totalAmount: provider.netTotalPrice,
              provider: provider,
              titleKey: 'confirmSale',
              confirmButtonTextKey: 'confirm',
            );
          },
        ) ??
        false;
  }

  /// Processes order with specified payment state
  static Future<void> _processOrder(
    BuildContext context,
    SalesProvider provider,
    PaymentState paymentState,
  ) async {
    await provider.addPayment(
      paymentState: paymentState,
      context: context,
    );
  }
}
