import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:mahaly/widgets/sales/common/order_confirmation_button.dart';

/// Component for order action buttons (confirm button)
class OrderActionSection extends StatelessWidget {
  final SalesProvider provider;
  final bool compactLayout;
  final PaymentState? paymentState;
  final dynamic orderId;
  final VoidCallback? onOrderProcessed;

  const OrderActionSection({
    super.key,
    required this.provider,
    required this.compactLayout,
    this.paymentState,
    this.orderId,
    this.onOrderProcessed,
  });

  @override
  Widget build(BuildContext context) {
    return OrderConfirmationButton(
      provider: provider,
      paymentState: paymentState ?? provider.derivedPaymentState,
      orderId: orderId,
      onOrderProcessed: onOrderProcessed,
    );
  }
}
