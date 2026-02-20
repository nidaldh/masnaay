import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:mahaly/widgets/sales/desktop/cart_card.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_section.dart';
import 'package:mahaly/widgets/sales/desktop/payment_dialog.dart';
import 'package:mahaly/widgets/sales/common/order_confirmation_handler.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

class TransactionRail extends StatelessWidget {
  final dynamic orderId;
  final VoidCallback onCustomerSelected;

  const TransactionRail({
    super.key,
    this.orderId,
    required this.onCustomerSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<SalesProvider>(
      builder: (context, provider, child) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              left: BorderSide(
                color: theme.dividerColor.withAlpha(50),
              ),
            ),
          ),
          child: Column(
            children: [
              // Header: Customer & Date
              Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: Column(
                  children: [
                    // Removed DateSectionCard
                    SizedBox(height: Sizes.height_12),
                    // Removed CustomerInfoSection
                  ],
                ),
              ),

              // Body: Cart
              const Expanded(
                child: CartCard(),
              ),

              // Footer: Summary & Action
              _buildFooter(context, provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooter(BuildContext context, SalesProvider provider) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OrderSummarySection(provider: provider),
          SizedBox(height: Sizes.height_16),
          _buildActionButton(context, provider),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, SalesProvider provider) {
    final theme = Theme.of(context);

    // Check if we can proceed to payment
    final hasItems = provider.selectedProducts.isNotEmpty ||
        (provider.noteController.text.isNotEmpty &&
            provider.totalController.text.isNotEmpty);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: hasItems
            ? () {
                if (provider.requiredAmount <= 0) {
                  OrderConfirmationHandler.handleOrderConfirmation(
                    context: context,
                    provider: provider,
                    paymentState: PaymentState.fullyPaid,
                    orderId: orderId,
                  );
                } else {
                  _showPaymentDialog(context, provider);
                }
              }
            : null,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
          backgroundColor: theme.colorScheme.secondary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
        ),
        icon: const Icon(Icons.payment, color: Colors.white),
        label: Text(
          'pay'.tr(),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  void _showPaymentDialog(BuildContext context, SalesProvider provider) {
    showDialog(
      context: context,
      builder: (context) => PaymentDialog(
        provider: provider,
        orderId: orderId,
      ),
    ).then((value) {
      // Handle any state updates if needed when dialog closes
    });
  }
}
