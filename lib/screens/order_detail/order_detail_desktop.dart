import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/share_order_util.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';

class OrderDetailDesktop extends StatelessWidget {
  final OrderModel orderDetails;
  final dynamic orderId;
  final Function(dynamic) onDelete;
  final Function(dynamic) showDeleteConfirmDialog;

  const OrderDetailDesktop({
    super.key,
    required this.orderDetails,
    required this.orderId,
    required this.onDelete,
    required this.showDeleteConfirmDialog,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildOrderStatusBanner(colorScheme),
        SizedBox(height: Sizes.height_24),

        // Main content area with two-column layout
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column - Order info and summary
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  _buildOrderInfoCard(colorScheme, context),
                  SizedBox(height: Sizes.height_20),
                  _buildOrderSummary(colorScheme),
                  SizedBox(height: Sizes.height_20),
                  _buildActionButtons(context, colorScheme),
                ],
              ),
            ),
            SizedBox(width: Sizes.width_24),
            Expanded(
              flex: 3,
              child:
                  _buildProductList(orderDetails.products ?? [], colorScheme),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderStatusBanner(ColorScheme colorScheme) {
    final bool isPaid = orderDetails.unpaidAmount <= 0;
    final Color statusColor = isPaid ? Colors.green : Colors.orange;
    final String statusText = isPaid ? 'مدفوع بالكامل' : 'دفع جزئي';

    // Calculate payment progress percentage
    final double paymentProgress = isPaid
        ? 1.0
        : ((orderDetails.totalPrice - orderDetails.unpaidAmount) /
            orderDetails.totalPrice);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_16,
        horizontal: Sizes.paddingAll_24,
      ),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        border: Border.all(color: statusColor, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: Sizes.size_50,
            height: Sizes.size_50,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: Sizes.textSize_18,
                ),
              ),
              if (!isPaid)
                Text(
                  'تم دفع ${(paymentProgress * 100).toStringAsFixed(1)}% من قيمة الطلب',
                  style: TextStyle(
                    color: statusColor.withOpacity(0.8),
                    fontSize: Sizes.textSize_14,
                  ),
                ),
            ],
          ),
          Spacer(),
          if (!isPaid) ...[
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'المبلغ المتبقي',
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                Text(
                  numberFormatter.format(orderDetails.unpaidAmount),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: Sizes.textSize_16,
                    color: colorScheme.error,
                  ),
                ),
              ],
            ),
            SizedBox(width: Sizes.width_30),
            SizedBox(
              height: Sizes.height_45,
              width: Sizes.width_45,
              child: CircularProgressIndicator(
                value: paymentProgress,
                backgroundColor: Colors.grey.withAlpha(30),
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                strokeWidth: 5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderInfoCard(ColorScheme colorScheme, BuildContext context) {
    return _buildDecoratedCard(
      children: [
        Row(
          children: [
            Icon(Icons.info_outline,
                color: colorScheme.primary, size: Sizes.iconSize_24),
            SizedBox(width: Sizes.width_12),
            Text(
              'معلومات الطلب',
              style: TextStyle(
                fontSize: Sizes.textSize_20,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        Divider(height: Sizes.height_30),
        _buildInfoSection('التفاصيل الأساسية', [
          GestureDetector(
            onTap: () {
              if (orderDetails.contactId != null) {
                router.push('/customer/${orderDetails.contactId}');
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
            'رقم الطلب:',
            '#$orderId',
            colorScheme,
            fontSize: Sizes.textSize_16,
          ),
        ]),
        SizedBox(height: Sizes.height_15),
        _buildInfoSection('تفاصيل الوقت', [
          _buildOrderDetailRow(
            'تاريخ الطلب:',
            DateFormat('yyyy-MM-dd').format(orderDetails.date),
            colorScheme,
          ),
          _buildOrderDetailRow(
            'وقت الطلب:',
            DateFormat('kk:mm').format(orderDetails.date),
            colorScheme,
          ),
        ]),
      ],
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: Sizes.textSize_16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: Sizes.height_10),
        ...children,
      ],
    );
  }

  Widget _buildOrderDetailRow(
      String label, String value, ColorScheme colorScheme,
      {Color? color, Widget? trailing, double? fontSize}) {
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
                      fontSize: fontSize ?? Sizes.textSize_14,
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
            Icon(Icons.shopping_bag_outlined,
                color: colorScheme.primary, size: Sizes.iconSize_24),
            SizedBox(width: Sizes.width_12),
            Text(
              'الاصناف (${products.length})',
              style: TextStyle(
                fontSize: Sizes.textSize_20,
                fontWeight: FontWeight.w500,
                color: colorScheme.primary,
              ),
            ),
            Spacer(),
            // Search field for filtering products in large orders
            if (products.length > 3)
              Container(
                width: Sizes.width_200,
                height: Sizes.height_40,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withAlpha(50),
                  borderRadius: BorderRadius.circular(Sizes.radius_20),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'بحث عن صنف...',
                    prefixIcon: Icon(Icons.search, size: Sizes.iconSize_20),
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(vertical: Sizes.paddingAll_10),
                  ),
                ),
              ),
          ],
        ),
        Divider(height: Sizes.height_30),
        // Enhanced product list with column headers
        Row(
          children: [
            SizedBox(width: Sizes.width_50),
            Expanded(
              flex: 3,
              child: Text(
                'اسم الصنف',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                'السعر',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                'الكمية',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                'المجموع',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: Sizes.height_10),
        // Product list with elegant hover effects
        ...products.asMap().entries.map((entry) {
          final int index = entry.key;
          final OrderProduct product = entry.value;

          return _buildProductRow(product, colorScheme, index % 2 == 0);
        }),
      ],
    );
  }

  Widget _buildProductRow(
      OrderProduct product, ColorScheme colorScheme, bool isEven) {
    return Container(
      decoration: BoxDecoration(
        color: isEven ? colorScheme.surfaceContainerLowest : Colors.transparent,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_12, horizontal: Sizes.paddingAll_10),
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_5),
      child: Row(
        children: [
          Container(
            width: Sizes.width_35,
            height: Sizes.height_35,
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
          SizedBox(width: Sizes.width_15),
          Expanded(
            flex: 3,
            child: Text(
              product.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: Sizes.textSize_14,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              numberFormatter.format(product.price),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: Sizes.textSize_14,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              product.quantity.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: Sizes.textSize_14,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              numberFormatter.format(product.price * product.quantity),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: Sizes.textSize_14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(ColorScheme colorScheme) {
    return _buildDecoratedCard(
      children: [
        Row(
          children: [
            Icon(Icons.receipt_long,
                color: colorScheme.primary, size: Sizes.iconSize_24),
            SizedBox(width: Sizes.width_12),
            Text(
              'ملخص الطلب',
              style: TextStyle(
                fontSize: Sizes.textSize_20,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        Divider(height: Sizes.height_30),

        // Two column layout for summary items
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left side - Price details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryRow(
                    'مجموع المنتجات',
                    numberFormatter.format(orderDetails.totalPrice +
                        (orderDetails.totalDiscount ?? 0)),
                    colorScheme.onSurface,
                  ),
                  if ((orderDetails.totalDiscount ?? 0) > 0)
                    _buildSummaryRow(
                      'الخصم',
                      '- ${numberFormatter.format(orderDetails.totalDiscount)}',
                      colorScheme.error,
                    ),
                  _buildSummaryRow(
                    'المجموع النهائي',
                    numberFormatter.format(orderDetails.totalPrice),
                    colorScheme.onSurface,
                  ),
                ],
              ),
            ),
          ],
        ),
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
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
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
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
            onPressed: () {
              router.push('/edit-order', extra: orderDetails);
            },
            icon: Icon(Icons.edit),
            label: Text('تعديل الطلب'),
          ),
        ),
        SizedBox(width: Sizes.width_12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_16, horizontal: Sizes.paddingAll_24),
          ),
          onPressed: () async {
            await OrderShareUtil.shareOrder(orderDetails);
            successSnackBar('جاري طباعة الفاتورة...');
          },
          icon: Icon(Icons.print),
          label: Text('طباعة'),
        ),
        SizedBox(width: Sizes.width_12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_16, horizontal: Sizes.paddingAll_24),
            foregroundColor: colorScheme.error,
          ),
          onPressed: () => showDeleteConfirmDialog(orderId),
          icon: Icon(Icons.delete),
          label: Text('حذف'),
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
      padding: EdgeInsets.all(Sizes.paddingAll_24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
