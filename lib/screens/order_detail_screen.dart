import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/order/order_detail/order_detail_desktop.dart';
import 'package:mahaly/screens/order/order_detail/order_detail_mobile.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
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
        errorSnackBar(context, 'فشل في جلب تفاصيل الطلب');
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
        successSnackBar(context, 'تم حذف الطلب بنجاح');
        context.read<ProductProvider>().fetchProducts();
        GoRouter.of(context).pop();
      } else {
        errorSnackBar(context, 'فشل في حذف الطلب');
      }
    } catch (e) {
      errorSnackBar(context, 'حدث خطأ أثناء حذف الطلب: $e');
    }
  }

  void _showDeleteConfirmationDialog(dynamic orderId) {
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
              : _buildResponsiveLayout(),
    );
  }

  Widget _buildResponsiveLayout() {
    return ResponsiveUtils.isLargeScreen(context)
        ? OrderDetailDesktop(
            orderDetails: orderDetails!,
            orderId: widget.orderId,
            onDelete: deleteOrderFromApi,
            showDeleteConfirmDialog: _showDeleteConfirmationDialog,
          )
        : OrderDetailMobile(
            orderDetails: orderDetails!,
            orderId: widget.orderId,
            onDelete: deleteOrderFromApi,
            showDeleteConfirmDialog: _showDeleteConfirmationDialog,
          );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding:
          EdgeInsets.all(ResponsiveUtils.getPaddingForScreenType(context).left),
      child: Column(
        children: [
          _buildShimmerSkeletonCard(height: 100),
          SizedBox(height: Sizes.height_16),
          _buildShimmerSkeletonCard(height: 200),
          SizedBox(height: Sizes.height_16),
          _buildShimmerSkeletonCard(height: 120),
        ],
      ),
    );
  }

  Widget _buildShimmerSkeletonCard({required double height}) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
      ),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: height,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(Sizes.radius_15),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: -1.0, end: 2.0),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeInOut,
            builder: (context, value, _) {
              return FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1.0,
                child: Transform.translate(
                  offset: Offset(value * MediaQuery.of(context).size.width, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.grey.shade200,
                          Colors.grey.shade100,
                          Colors.grey.shade200,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
            onEnd: () {
              if (isLoading) {
                setState(() {});
              }
            },
          ),
        ],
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
              color: colorScheme.onSurface.withAlpha(70),
            ),
          ),
          SizedBox(height: Sizes.height_25),
          ElevatedButton.icon(
            onPressed: () => fetchOrderDetailsFromApi(widget.orderId),
            icon: Icon(Icons.refresh),
            label: Text('إعادة المحاولة'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_16,
                  vertical: Sizes.paddingAll_12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsDropDown(ColorScheme colorScheme) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
            navigateTo(AppPaths.editOrder, extra: orderDetails);
            break;
          case 'delete':
            _showDeleteConfirmationDialog(widget.orderId);
            break;
          case 'share':
            successSnackBar(context, 'جاري مشاركة تفاصيل الطلب...');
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
