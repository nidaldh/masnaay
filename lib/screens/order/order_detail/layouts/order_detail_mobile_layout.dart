import 'package:flutter/material.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_action_buttons.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_info_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_notes_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_status_banner.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_summary_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/product_list/product_list_mobile.dart';

/// Mobile layout for the Order Detail Screen
class OrderDetailMobileLayout extends StatelessWidget {
  final OrderModel orderDetails;
  final dynamic orderId;
  final Function(dynamic) onDelete;
  final Function(dynamic) showDeleteConfirmDialog;

  const OrderDetailMobileLayout({
    super.key,
    required this.orderDetails,
    required this.orderId,
    required this.onDelete,
    required this.showDeleteConfirmDialog,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OrderStatusBanner(
          orderDetails: orderDetails,
          isMobile: true,
        ),
        SizedBox(height: Sizes.height_16),
        OrderInfoCard(
          orderDetails: orderDetails,
          orderId: orderId,
          isMobile: true,
        ),
        SizedBox(height: Sizes.height_16),
        OrderNotesCard(
          orderDetails: orderDetails,
          isMobile: true,
        ),
        SizedBox(height: Sizes.height_16),
        ProductListMobile(
          products: orderDetails.products ?? [],
        ),
        SizedBox(height: Sizes.height_16),
        OrderSummaryCard(
          orderDetails: orderDetails,
          isMobile: true,
        ),
        SizedBox(height: Sizes.height_24),
        OrderActionButtons(
          orderDetails: orderDetails,
          orderId: orderId,
          showDeleteConfirmDialog: showDeleteConfirmDialog,
          isMobile: true,
        ),
      ],
    );
  }
}
