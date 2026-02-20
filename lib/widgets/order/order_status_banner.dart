import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

/// A reusable order status banner widget.
///
/// This widget displays the payment status of an order with
/// visual indicators and progress information.
class OrderStatusBanner extends StatelessWidget {
  /// The order details to display status for
  final OrderModel orderDetails;

  /// Whether this is for mobile layout (affects styling)
  final bool isMobile;

  /// Custom padding for the banner
  final EdgeInsetsGeometry? padding;

  const OrderStatusBanner({
    super.key,
    required this.orderDetails,
    this.isMobile = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isPaid = orderDetails.unpaidAmount <= 0;
    final Color statusColor = isPaid ? Colors.green : Colors.orange;
    final String statusText =
        isPaid ? 'fullyPaid'.tr() : 'partialPayment'.tr();

    // Calculate payment progress percentage
    final double paymentProgress = isPaid
        ? 1.0
        : ((orderDetails.totalPrice - orderDetails.unpaidAmount) /
            orderDetails.totalPrice);

    final effectivePadding = padding ??
        EdgeInsets.symmetric(
          vertical: isMobile ? Sizes.paddingAll_12 : Sizes.paddingAll_16,
          horizontal: isMobile ? Sizes.paddingAll_16 : Sizes.paddingAll_24,
        );

    return Container(
      width: double.infinity,
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: statusColor.withAlpha(10),
        borderRadius: BorderRadius.circular(
          isMobile ? Sizes.radius_10 : Sizes.radius_15,
        ),
        border: Border.all(color: statusColor, width: 1),
      ),
      child: Row(
        children: [
          if (!isMobile) ...[
            Container(
              width: Sizes.size_50,
              height: Sizes.size_50,
              decoration: BoxDecoration(
                color: statusColor.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  isPaid ? Icons.check_circle : Icons.pending,
                  color: statusColor,
                  size: Sizes.iconSize_30,
                ),
              ),
            ),
            SizedBox(width: Sizes.width_16),
          ] else ...[
            Icon(
              isPaid ? Icons.check_circle : Icons.pending,
              color: statusColor,
            ),
            SizedBox(width: Sizes.width_8),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                statusText,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (!isPaid && !isMobile)
                Text(
                  'orderPaymentProgress'
                      .tr(args: [(paymentProgress * 100).toStringAsFixed(1)]),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: statusColor.withAlpha(8),
                      ),
                ),
            ],
          ),
          const Spacer(),
          if (!isPaid) ...[
            if (!isMobile) ...[
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                  'remainingAmount'.tr(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withAlpha(70),
                        ),
                  ),
                  Text(
                    numberFormatter.format(orderDetails.unpaidAmount),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.error,
                        ),
                  ),
                ],
              ),
              SizedBox(width: Sizes.width_30),
            ],
            SizedBox(
              height: isMobile ? Sizes.height_20 : Sizes.height_45,
              width: isMobile ? Sizes.width_20 : Sizes.width_45,
              child: CircularProgressIndicator(
                value: paymentProgress,
                backgroundColor: Colors.grey.withAlpha(30),
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                strokeWidth: isMobile ? 3 : 5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
