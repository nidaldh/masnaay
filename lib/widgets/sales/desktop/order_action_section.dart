import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/desktop/payment_section.dart';

/// Component for order action buttons (confirm button)
class OrderActionSection extends StatelessWidget {
  final SalesProvider provider;
  final bool compactLayout;
  final bool isLoading;
  final PaymentState paymentState;
  final VoidCallback onConfirm;

  const OrderActionSection({
    super.key,
    required this.provider,
    required this.compactLayout,
    required this.isLoading,
    required this.paymentState,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withAlpha(50),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: provider.selectedProducts.isEmpty ||
                    isLoading ||
                    ((paymentState == PaymentState.partiallyPaid ||
                            paymentState == PaymentState.notPaid) &&
                        provider.selectedContact == null)
                ? null
                : onConfirm,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                vertical:
                    compactLayout ? Sizes.paddingAll_12 : Sizes.paddingAll_16,
              ),
              backgroundColor: theme.colorScheme.secondary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.withOpacity(0.3),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
            ),
            icon: isLoading
                ? SizedBox(
                    width: Sizes.size_20,
                    height: Sizes.size_20,
                    child: CircularProgressIndicator(
                      strokeWidth: Sizes.size_2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Icon(
                    Icons.shopping_cart_checkout,
                    size: Sizes.iconSize_20,
                  ),
            label: Text(
              "confirm_order_button_label".tr(),
            ),
          ),
        ],
      ),
    );
  }
}
