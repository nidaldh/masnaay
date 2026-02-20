import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/main.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/share_order_util.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';

class OrderDetailScreen extends StatefulWidget {
  final dynamic orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final String baseUri = '/api/v1/orders/';
  bool isLoading = false;
  OrderModel? orderDetails;

  @override
  void initState() {
    super.initState();
    fetchOrderDetailsFromApi(widget.orderId);
  }

  Future<void> fetchOrderDetailsFromApi(dynamic orderId) async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await ApiClient.get('$baseUri$orderId');
      if (response.statusCode == 200) {
        setState(() {
          orderDetails = OrderModel.fromJson(response.data);
        });
      } else {
        setState(() {
          orderDetails = null;
        });
        errorSnackBar('فشل في جلب تفاصيل الطلب');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      setState(() {
        orderDetails = null;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> deleteOrderFromApi(dynamic orderId) async {
    try {
      final response = await ApiClient.delete('$baseUri$orderId');
      if (response.statusCode == 200) {
        successSnackBar('تم حذف الطلب بنجاح');
        mainContext.read<ProductProvider>().fetchProducts();
        router.pop();
      } else {
        errorSnackBar('فشل في حذف الطلب');
      }
    } catch (e) {
      errorSnackBar('حدث خطأ أثناء حذف الطلب: $e');
    }
  }

  void _showDeleteConfirmationDialog(BuildContext context, dynamic orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text('هل أنت متأكد أنك تريد حذف هذا الطلب؟'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await deleteOrderFromApi(orderId);
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return BaseScreen(
      title: 'تفاصيل الطلب #${widget.orderId}',
      actions: [
        _buildActionsDropDown(colorScheme),
      ],
      body: isLoading
          ? _buildLoadingState()
          : orderDetails == null
              ? _buildErrorState(colorScheme)
              : _buildOrderDetails(colorScheme),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        children: [
          // Order info skeleton
          _buildSkeletonCard(height: 100),
          SizedBox(height: Sizes.height_16),

          // Products skeleton
          _buildSkeletonCard(height: 200),
          SizedBox(height: Sizes.height_16),

          // Summary skeleton
          _buildSkeletonCard(height: 120),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard({required double height}) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
      ),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorState(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: Sizes.iconSize_65,
            color: colorScheme.error,
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'لم يتم العثور على تفاصيل الطلب.',
            style: TextStyle(
              fontSize: Sizes.textSize_18,
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          SizedBox(height: Sizes.height_25),
          ElevatedButton.icon(
            onPressed: () => fetchOrderDetailsFromApi(widget.orderId),
            icon: Icon(Icons.refresh),
            label: Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetails(ColorScheme colorScheme) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.paddingAll_8,
      ),
      child: Column(
        spacing: Sizes.height_16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderStatusBanner(colorScheme),
          _buildOrderInfoCard(colorScheme),
          _buildProductList(orderDetails!.products ?? [], colorScheme),
          _buildOrderSummary(colorScheme),
          _buildActionButtons(colorScheme),
        ],
      ),
    );
  }

  Widget _buildOrderStatusBanner(ColorScheme colorScheme) {
    final bool isPaid = orderDetails!.unpaidAmount <= 0;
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
        ],
      ),
    );
  }

  Widget _buildOrderInfoCard(ColorScheme colorScheme) {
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
        GestureDetector(
          onTap: () {
            if (orderDetails?.customerId != null) {
              router.push('/customer/${orderDetails?.customerId}');
            }
          },
          child: _buildOrderDetailRow(
            'الزبون:',
            orderDetails!.customerName ?? 'غير معروف',
            colorScheme,
          ),
        ),
        _buildOrderDetailRow(
          'التاريخ:',
          DateFormat('yyyy-MM-dd – kk:mm').format(orderDetails!.date),
          colorScheme,
        ),
        _buildOrderDetailRow(
          'رقم الطلب:',
          '#${widget.orderId}',
          colorScheme,
        ),
      ],
    );
  }

  Widget _buildOrderDetailRow(
      String label, String value, ColorScheme colorScheme,
      {Color? color}) {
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
              color: colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
          Expanded(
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
        ...products.map((product) {
          return Column(
            children: [
              Card(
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
                        numberFormatter
                            .format(product.price * product.quantity),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: Sizes.textSize_14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        })
      ],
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
              orderDetails!.totalPrice + (orderDetails!.totalDiscount ?? 0)),
          colorScheme.onSurface,
        ),
        if ((orderDetails!.totalDiscount ?? 0) > 0)
          _buildSummaryRow(
            'الخصم',
            '- ${numberFormatter.format(orderDetails!.totalDiscount)}',
            colorScheme.error,
          ),
        _buildSummaryRow(
          'المجموع النهائي',
          numberFormatter.format(orderDetails!.totalPrice),
          colorScheme.primary,
          fontSize: Sizes.textSize_14,
        ),
        if (orderDetails!.unpaidAmount > 0) ...[
          SizedBox(height: Sizes.height_8),
          _buildSummaryRow(
            'المبلغ المتبقي',
            numberFormatter.format(orderDetails!.unpaidAmount),
            colorScheme.error,
            isBold: true,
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

  Widget _buildActionButtons(ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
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
            padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
          ),
          onPressed: () async {
            // Implement print functionality
            await OrderShareUtil.shareOrder(orderDetails!);
            successSnackBar('جاري طباعة الفاتورة...');
          },
          icon: Icon(Icons.print),
          label: Text('طباعة'),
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
            color: Colors.black.withValues(alpha: 0.05),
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

  Widget _buildActionsDropDown(ColorScheme colorScheme) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
            router.push('/edit-order', extra: orderDetails);
            break;
          case 'delete':
            _showDeleteConfirmationDialog(context, widget.orderId);
            break;
          case 'share':
            successSnackBar('جاري مشاركة تفاصيل الطلب...');
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              Text('تعديل'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'share',
          child: Row(
            children: [
              Icon(Icons.share, color: colorScheme.secondary),
              SizedBox(width: Sizes.width_8),
              Text('مشاركة'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red),
              SizedBox(width: Sizes.width_8),
              Text('حذف'),
            ],
          ),
        ),
      ],
    );
  }
}
