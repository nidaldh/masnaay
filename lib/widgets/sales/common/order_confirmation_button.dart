import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/common/order_confirmation_handler.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:easy_localization/easy_localization.dart';

/// Reusable confirmation button for orders
/// Used in both Footer (mobile) and OrderActionSection (desktop)
class OrderConfirmationButton extends StatefulWidget {
  final SalesProvider provider;
  final PaymentState? paymentState;
  final dynamic orderId;
  final bool showIcon;
  final VoidCallback? onOrderProcessed;

  const OrderConfirmationButton({
    super.key,
    required this.provider,
    this.paymentState,
    this.orderId,
    this.showIcon = true,
    this.onOrderProcessed,
  });

  @override
  State<OrderConfirmationButton> createState() =>
      _OrderConfirmationButtonState();
}

class _OrderConfirmationButtonState extends State<OrderConfirmationButton> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canSubmit = OrderConfirmationHandler.canSubmitOrder(
      provider: widget.provider,
      paymentState: widget.paymentState,
      isLoading: _isLoading,
    );

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: canSubmit ? _handleConfirmation : null,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_16,
          ),
          backgroundColor: theme.colorScheme.secondary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.withValues(alpha: 0.3),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
        ),
        icon: _buildIcon(theme),
        label: _buildLabel(theme),
      ),
    );
  }

  Widget _buildIcon(ThemeData theme) {
    if (!widget.showIcon) return const SizedBox.shrink();

    if (_isLoading) {
      return SizedBox(
        width: Sizes.size_20,
        height: Sizes.size_20,
        child: CircularProgressIndicator(
          strokeWidth: Sizes.size_2,
          valueColor: AlwaysStoppedAnimation<Color>(
            theme.colorScheme.onPrimaryContainer,
          ),
        ),
      );
    }

    return Icon(
      widget.orderId != null ? Icons.save : Icons.shopping_cart_checkout,
      color: Colors.white,
    );
  }

  Widget _buildLabel(ThemeData theme) {
    if (_isLoading) {
      return SizedBox(
        height: Sizes.height_25,
        width: Sizes.width_20,
        child: CircularProgressIndicator(
          strokeWidth: Sizes.size_5,
          color: theme.colorScheme.onPrimaryContainer,
        ),
      );
    }

    return Text(
      widget.orderId != null
          ? 'confirmEdits'.tr()
          : (widget.paymentState != null
              ? 'confirmOrderButtonLabel'.tr()
              : 'confirmSale'.tr()),
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Future<void> _handleConfirmation() async {
    setState(() => _isLoading = true);

    try {
      await OrderConfirmationHandler.handleOrderConfirmation(
        context: context,
        provider: widget.provider,
        paymentState: widget.paymentState,
        orderId: widget.orderId,
        onOrderProcessed: widget.onOrderProcessed,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
