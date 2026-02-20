import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';

class OrderDetailScreen extends StatefulWidget {
  final dynamic orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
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
      final response = await ApiService().getRequest('/api/v1/orders/$orderId');
      if (response.statusCode == 200) {
        setState(() {
          orderDetails = OrderModel.fromJson(response.data);
        });
      } else {
        setState(() {
          orderDetails = null;
        });
        errorSnackBar('Failed to fetch order details');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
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
      final response = await ApiService().deleteRequest('/api/orders/$orderId');
      if (response.statusCode == 200) {
        successSnackBar('تم حذف الطلب بنجاح');
        Get.find<ProductController>().refreshProducts();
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
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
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
      title: 'تفاصيل الطلب',
      actions: [
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () =>
              _showDeleteConfirmationDialog(context, widget.orderId),
        ),
      ],
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_10),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : orderDetails == null
                ? Center(
                    child: Text(
                      'لم يتم العثور على تفاصيل الطلب.',
                      style: TextStyle(
                        fontSize: Sizes.textSize_18,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      spacing: Sizes.height_10,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDecoratedCard(
                          children: [
                            _buildOrderDetailRow(
                              'الزبون:',
                              orderDetails!.customerName ?? 'غير معروف',
                              colorScheme,
                            ),
                            _buildOrderDetailRow(
                              'التاريخ:',
                              DateFormat('yyyy-MM-dd – kk:mm')
                                  .format(orderDetails!.date),
                              colorScheme,
                            ),
                          ],
                        ),
                        _buildProductList(
                            orderDetails!.products ?? [], colorScheme),
                        _buildDecoratedCard(
                          children: [
                            if ((orderDetails!.totalDiscount ?? 0) > 0)
                              _buildSummaryRow(
                                'الخصم',
                                '₪${orderDetails!.totalDiscount?.toStringAsFixed(1) ?? '0.0'}',
                                colorScheme.error,
                              ),
                            _buildSummaryRow(
                              'قيمة الفاتورة',
                              '₪${orderDetails!.totalPrice.toStringAsFixed(1)}',
                              colorScheme.primary,
                            ),
                            if (orderDetails!.unpaidAmount > 0) ...[
                              _buildOrderDetailRow(
                                'المبلغ المتبقي:',
                                '₪${(orderDetails!.unpaidAmount).toStringAsFixed(1)}',
                                colorScheme,
                                color: colorScheme.error,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
      ),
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
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          Expanded(
            child: Text(
              value,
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'الاصناف',
              style: TextStyle(
                fontSize: Sizes.textSize_16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        ...products.map((product) {
          return Column(
            children: [
              ListTile(
                contentPadding:
                    EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
                title: Text(
                  product.name,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: Sizes.textSize_14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: Text(
                  '${product.quantity} × ₪${product.price.toStringAsFixed(1)}',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: Sizes.textSize_12,
                  ),
                ),
              ),
              Divider(thickness: Sizes.size_1, color: Colors.grey),
            ],
          );
        })
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 0),
      title: Text(
        label,
        style:
            TextStyle(fontSize: Sizes.textSize_16, fontWeight: FontWeight.w600),
      ),
      trailing: Text(
        value,
        style: TextStyle(
          fontSize: Sizes.textSize_14,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildDecoratedCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: Sizes.radius_8,
            offset: Offset(Sizes.offset_2, Sizes.offset_2),
          ),
        ],
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(children: children),
    );
  }
}
