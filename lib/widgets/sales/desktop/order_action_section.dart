import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:mahaly/widgets/sales/common/order_confirmation_button.dart';

/// Component for order action buttons (confirm button)
class OrderActionSection extends StatelessWidget {
  final SalesProvider provider;
  final bool compactLayout;
  final PaymentState paymentState;
  final dynamic orderId;

  const OrderActionSection({
    super.key,
    required this.provider,
    required this.compactLayout,
    required this.paymentState,
    this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border:
            Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.1)),
      ),
      child: OrderConfirmationButton(
        provider: provider,
        paymentState: paymentState,
        orderId: orderId,
      ),
    );
  }
}
