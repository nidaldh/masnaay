import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/decorated_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/detail_rows/summary_row_widget.dart';

/// A reusable order summary card widget.
///
/// This widget displays order financial summary with totals,
/// discounts, and net amounts with consistent styling.
class OrderSummaryCard extends StatelessWidget {
  /// The order details to display summary for
  final OrderModel orderDetails;

  /// Whether this is for mobile layout (affects styling)
  final bool isMobile;

  /// Custom padding for the card
  final EdgeInsetsGeometry? padding;

  const OrderSummaryCard({
    super.key,
    required this.orderDetails,
    this.isMobile = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final effectivePadding = padding ??
        EdgeInsets.all(
          isMobile ? Sizes.paddingAll_16 : Sizes.paddingAll_24,
        );

    return DecoratedCard(
      padding: effectivePadding,
      children: [
        Row(
          children: [
            Icon(
              Icons.receipt_long,
              color: colorScheme.primary,
              size: isMobile ? Sizes.iconSize_20 : Sizes.iconSize_24,
            ),
            SizedBox(width: isMobile ? Sizes.width_8 : Sizes.width_12),
            Text(
              'orderSummary'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
            ),
          ],
        ),
        Divider(height: isMobile ? Sizes.height_20 : Sizes.height_30),
        if (isMobile) ...[
          _buildSubtotalRow(context, colorScheme),
          if ((orderDetails.totalDiscount ?? 0) > 0)
            _buildDiscountRow(context, colorScheme),
          Divider(height: Sizes.height_10),
          _buildNetTotalRow(context, colorScheme),
        ] else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSubtotalRow(context, colorScheme),
                    if ((orderDetails.totalDiscount ?? 0) > 0)
                      _buildDiscountRow(context, colorScheme),
                    _buildNetTotalRow(context, colorScheme),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSubtotalRow(BuildContext context, ColorScheme colorScheme) {
    return SummaryRowWidget(
      label: 'subtotal'.tr(),
      value: numberFormatter.format(
        orderDetails.totalPrice + (orderDetails.totalDiscount ?? 0),
      ),
      valueColor: colorScheme.onSurface,
    );
  }

  Widget _buildDiscountRow(BuildContext context, ColorScheme colorScheme) {
    return SummaryRowWidget(
      label: 'discount'.tr(),
      value: '- ${numberFormatter.format(orderDetails.totalDiscount ?? 0)}',
      valueColor: colorScheme.error,
    );
  }

  Widget _buildNetTotalRow(BuildContext context, ColorScheme colorScheme) {
    return SummaryRowWidget(
      label: 'netTotal'.tr(),
      value: numberFormatter.format(orderDetails.totalPrice),
      valueColor: isMobile ? colorScheme.primary : colorScheme.onSurface,
      isBold: true,
      textStyle: isMobile ? null : Theme.of(context).textTheme.titleMedium,
    );
  }
}
