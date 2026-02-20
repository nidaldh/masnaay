import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/share_order_util.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';

/// Mobile layout for the Order Detail Screen
class OrderDetailMobile extends StatelessWidget {
  final OrderModel orderDetails;
  final dynamic orderId;
  final Function(dynamic) onDelete;
  final Function(dynamic) showDeleteConfirmDialog;

  const OrderDetailMobile({
    super.key,
    required this.orderDetails,
    required this.orderId,
    required this.onDelete,
    required this.showDeleteConfirmDialog,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.paddingAll_8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderStatusBanner(colorScheme),
          SizedBox(height: Sizes.height_16),
          _buildOrderInfoCard(colorScheme, context),
          SizedBox(height: Sizes.height_16),
          _buildProductList(orderDetails.products ?? [], colorScheme),
          SizedBox(height: Sizes.height_16),
          _buildOrderSummary(colorScheme),
          SizedBox(height: Sizes.height_24),
          _buildActionButtons(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildOrderStatusBanner(ColorScheme colorScheme) {
    final bool isPaid = orderDetails.unpaidAmount <= 0;
    final Color statusColor = isPaid ? Colors.green : Colors.orange;
    final String statusText = isPaid ? 'مدفوع بالكامل' : 'دفع جزئي';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_12,
        horizontal: Sizes.paddingAll_16,
      ),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        border: Border.all(color: statusColor, width: 1),
      ),
      child: Row(
        children: [
          Icon(
            isPaid ? Icons.check_circle : Icons.pending,
            color: statusColor,
          ),
          SizedBox(width: Sizes.width_8),
          Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
              fontSize: Sizes.textSize_16,
            ),
          ),
          const Spacer(),
          // Show status with progress icon for better visual feedback
          if (!isPaid)
            CircularProgressIndicator(
              value: 1 - (orderDetails.unpaidAmount / orderDetails.totalPrice),
              backgroundColor: Colors.grey.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              strokeWidth: 3,
            ),
        ],
      ),
    );
  }

  Widget _buildOrderInfoCard(ColorScheme colorScheme, BuildContext context) {
    return _buildDecoratedCard(
      children: [
        Row(
          children: [
            Icon(Icons.info_outline, color: colorScheme.primary),
            SizedBox(width: Sizes.width_8),
            Text(
              'معلومات الطلب',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        Divider(height: Sizes.height_20),
        GestureDetector(
          onTap: () {
            if (orderDetails.contactId != null) {
              navigateTo('/customer/${orderDetails.contactId}');
            }
          },
          child: _buildOrderDetailRow(
            'الزبون:',
            orderDetails.name ?? 'غير معروف',
            colorScheme,
            trailing: orderDetails.contactId != null
                ? Icon(Icons.arrow_forward_ios,
                    size: Sizes.iconSize_16, color: colorScheme.primary)
                : null,
          ),
        ),
        _buildOrderDetailRow(
          'التاريخ:',
          DateFormat('yyyy-MM-dd – kk:mm').format(orderDetails.date),
          colorScheme,
        ),
        _buildOrderDetailRow(
          'رقم الطلب:',
          '#$orderId',
          colorScheme,
        ),
      ],
    );
  }

  Widget _buildOrderDetailRow(
      String label, String value, ColorScheme colorScheme,
      {Color? color, Widget? trailing}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                      fontWeight: FontWeight.bold,
                      color: color ?? colorScheme.primary,
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  SizedBox(width: Sizes.width_5),
                  trailing,
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(
      List<OrderProduct> products, ColorScheme colorScheme) {
    return _buildDecoratedCard(
      children: [
        Row(
          children: [
            Icon(Icons.shopping_bag_outlined, color: colorScheme.primary),
            SizedBox(width: Sizes.width_8),
            Text(
              'الاصناف (${products.length})',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.w500,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        Divider(height: Sizes.height_25),
        // Enhanced product list with animation effects
        ...products.asMap().entries.map((entry) {
          final int index = entry.key;
          final OrderProduct product = entry.value;

          return TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 300 + (index * 100)),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  // offset: (1 - value) * 20,
                  offset: Offset(0, (1 - value) * 20),
                  child: _buildProductCard(product, colorScheme),
                ),
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildProductCard(OrderProduct product, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_5),
      color: colorScheme.surfaceContainerHighest.withAlpha(30),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_10),
        child: Row(
          children: [
            Container(
              width: Sizes.width_40,
              height: Sizes.height_40,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
              child: Center(
                child: Text(
                  '${product.quantity}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            SizedBox(width: Sizes.width_10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: Sizes.textSize_14,
                    ),
                  ),
                  Text(
                    numberFormatter.format(product.price),
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontSize: Sizes.textSize_12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              numberFormatter.format(product.price * product.quantity),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: Sizes.textSize_14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(ColorScheme colorScheme) {
    return _buildDecoratedCard(
      children: [
        Row(
          children: [
            Icon(Icons.receipt_long, color: colorScheme.primary),
            SizedBox(width: Sizes.width_8),
            Text(
              'ملخص الطلب',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        Divider(height: Sizes.height_25),
        _buildSummaryRow(
          'مجموع المنتجات',
          numberFormatter.format(
              orderDetails.totalPrice + (orderDetails.totalDiscount ?? 0)),
          colorScheme.onSurface,
        ),
        if ((orderDetails.totalDiscount ?? 0) > 0)
          _buildSummaryRow(
            'الخصم',
            '- ${numberFormatter.format(orderDetails.totalDiscount)}',
            colorScheme.error,
          ),
        Divider(height: Sizes.height_16),
        _buildSummaryRow(
          'المجموع النهائي',
          numberFormatter.format(orderDetails.totalPrice),
          colorScheme.primary,
          fontSize: Sizes.textSize_16,
          isBold: true,
        ),
        if (orderDetails.unpaidAmount > 0) ...[
          SizedBox(height: Sizes.height_8),
          _buildSummaryRow(
            'المبلغ المتبقي',
            numberFormatter.format(orderDetails.unpaidAmount),
            colorScheme.error,
            isBold: true,
            fontSize: Sizes.textSize_16,
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    Color color, {
    bool isBold = false,
    double? fontSize,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize ?? Sizes.textSize_14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: fontSize ?? Sizes.textSize_14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, ColorScheme colorScheme) {
    return Column(
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            minimumSize: Size(double.infinity, Sizes.height_50),
          ),
          onPressed: () {
            navigateTo('/edit-order', extra: orderDetails);
          },
          icon: Icon(Icons.edit),
          label: Text('تعديل الطلب'),
        ),
        SizedBox(height: Sizes.height_12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
                ),
                onPressed: () async {
                  await OrderShareUtil.shareOrder(orderDetails);
                  successSnackBar(
                      context, 'جاري طباعة الفاتورة...'); // Added context
                },
                icon: Icon(Icons.print),
                label: Text('طباعة'),
              ),
            ),
            SizedBox(width: Sizes.width_12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
                  foregroundColor: colorScheme.error,
                ),
                onPressed: () => showDeleteConfirmDialog(orderId),
                icon: Icon(Icons.delete),
                label: Text('حذف'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDecoratedCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: Sizes.radius_10,
            offset: Offset(Sizes.offset_2, Sizes.offset_2),
          ),
        ],
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
