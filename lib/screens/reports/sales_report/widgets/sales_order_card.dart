import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/reports/sales_report/utils/sales_report_utils.dart';

/// Widget for displaying sales order in card format (mobile)
class SalesOrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onTap;

  const SalesOrderCard({
    super.key,
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.height_8,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: InkWell(
        onTap: onTap ??
            () => SalesReportUtils.navigateToOrderDetails(context, order),
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              SizedBox(height: Sizes.height_12),
              _buildOrderDetails(context),
              SizedBox(height: Sizes.height_12),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.horizontal_8,
            vertical: Sizes.vertical_4,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(Sizes.radius_4),
          ),
          child: Text(
            '#${order.id}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.horizontal_8,
            vertical: Sizes.vertical_4,
          ),
          decoration: BoxDecoration(
            color: SalesReportUtils.getStatusColor(order).withOpacity(0.1),
            borderRadius: BorderRadius.circular(Sizes.radius_4),
          ),
          child: Text(
            SalesReportUtils.formatOrderStatus(order),
            style: theme.textTheme.bodySmall?.copyWith(
              color: SalesReportUtils.getStatusColor(order),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderDetails(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.person,
              size: Sizes.iconSize_16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: Sizes.width_8),
            Expanded(
              child: Text(
                order.name ?? 'unknown'.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: Sizes.height_8),
        Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: Sizes.iconSize_16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: Sizes.width_8),
            Text(
              dateFormatter.format(order.date),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'amount'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: Sizes.height_4),
              Text(
                numberFormatter.format(order.totalPrice),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.visibility, size: Sizes.iconSize_16),
                  SizedBox(width: Sizes.width_8),
                  Text('view'.tr()),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'print',
              child: Row(
                children: [
                  Icon(Icons.print, size: Sizes.iconSize_16),
                  SizedBox(width: Sizes.width_8),
                  Text('printOrder'.tr(args: [order.id.toString()])),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'view') {
              SalesReportUtils.navigateToOrderDetails(context, order);
            } else if (value == 'print') {
              // TODO: Implement print functionality
            }
          },
        ),
      ],
    );
  }
}
