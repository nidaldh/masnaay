import 'package:flutter/material.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_action_buttons.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_info_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_notes_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_status_banner.dart';
import 'package:mahaly/screens/order/order_detail/widgets/order_summary_card.dart';
import 'package:mahaly/screens/order/order_detail/widgets/product_list/product_list_desktop.dart';

class OrderDetailDesktopLayout extends StatelessWidget {
  final OrderModel orderDetails;
  final dynamic orderId;
  final Function(dynamic) onDelete;
  final Function(dynamic) showDeleteConfirmDialog;

  const OrderDetailDesktopLayout({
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
          isMobile: false,
        ),
        SizedBox(height: Sizes.height_24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column - Order info and summary
            Expanded(
              flex: 2,
              child: Column(
                spacing: Sizes.height_20,
                children: [
                  OrderInfoCard(
                    orderDetails: orderDetails,
                    orderId: orderId,
                    isMobile: false,
                  ),
                  OrderNotesCard(
                    orderDetails: orderDetails,
                    isMobile: false,
                  ),
                  OrderSummaryCard(
                    orderDetails: orderDetails,
                    isMobile: false,
                  ),
                  OrderActionButtons(
                    orderDetails: orderDetails,
                    orderId: orderId,
                    showDeleteConfirmDialog: showDeleteConfirmDialog,
                    isMobile: false,
                  ),
                ],
              ),
            ),
            SizedBox(width: Sizes.width_24),
            Expanded(
              flex: 3,
              child: ProductListDesktop(
                products: orderDetails.products ?? [],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
