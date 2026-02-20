import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/decorated_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/detail_rows/detail_row_widget.dart';
import 'package:mahaly/screens/order/order_detail/widgets/detail_rows/info_section_widget.dart';

/// A reusable order information card widget.
///
/// This widget displays order details like customer, date, order number
/// with consistent styling across mobile and desktop layouts.
class OrderInfoCard extends StatelessWidget {
  /// The order details to display
  final OrderModel orderDetails;

  /// The order ID to display
  final dynamic orderId;

  /// Whether this is for mobile layout (affects styling)
  final bool isMobile;

  /// Custom padding for the card
  final EdgeInsetsGeometry? padding;

  const OrderInfoCard({
    super.key,
    required this.orderDetails,
    required this.orderId,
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
              Icons.info_outline,
              color: colorScheme.primary,
              size: isMobile ? Sizes.iconSize_20 : Sizes.iconSize_24,
            ),
            SizedBox(width: isMobile ? Sizes.width_8 : Sizes.width_12),
            Text(
              'orderInfo'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
            ),
          ],
        ),
        Divider(height: isMobile ? Sizes.height_20 : Sizes.height_30),
        if (isMobile) ...[
          _buildCustomerRow(context, colorScheme),
          _buildDateRow(context, colorScheme),
          _buildOrderNumberRow(context, colorScheme),
        ] else ...[
          InfoSectionWidget(
            title: 'basicDetails'.tr(),
            children: [
              _buildCustomerRow(context, colorScheme),
              _buildOrderNumberRow(context, colorScheme),
              _buildDateRow(context, colorScheme),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCustomerRow(BuildContext context, ColorScheme colorScheme) {
    return GestureDetector(
      onTap: () {
        if (orderDetails.contactId != null) {
          navigateTo(AppPaths.contact
              .replaceFirst(':contactId', orderDetails.contactId!.toString()));
        }
      },
      child: DetailRowWidget(
        label: 'orderCustomerLabel'.tr(),
        value: orderDetails.name ?? 'unknown'.tr(),
        trailing: orderDetails.contactId != null
            ? Icon(
                Icons.arrow_forward_ios,
                size: Sizes.iconSize_16,
                color: colorScheme.primary,
              )
            : null,
      ),
    );
  }

  Widget _buildDateRow(BuildContext context, ColorScheme colorScheme) {
    final dateFormat = isMobile ? 'yyyy-MM-dd – kk:mm' : 'yyyy-MM-dd';
    return DetailRowWidget(
      label: 'orderDate'.tr(),
      value: DateFormat(dateFormat).format(orderDetails.date),
    );
  }

  Widget _buildOrderNumberRow(BuildContext context, ColorScheme colorScheme) {
    return DetailRowWidget(
      label: 'orderNumberLabel'.tr(),
      value: '#$orderId',
      valueTextStyle: isMobile ? null : Theme.of(context).textTheme.titleMedium,
    );
  }
}
