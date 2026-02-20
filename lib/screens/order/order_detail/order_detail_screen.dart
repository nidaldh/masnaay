import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/order/order_detail/layouts/order_detail_desktop_layout.dart';
import 'package:mahaly/screens/order/order_detail/layouts/order_detail_mobile_layout.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/common/error_state_widget.dart';
import 'package:mahaly/widgets/common/loading_state_widget.dart';
import 'package:mahaly/widgets/order/order_actions_dropdown.dart';
import 'package:provider/provider.dart';

class OrderDetailScreen extends StatefulWidget {
  final dynamic orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  // Constants
  static const String _baseUri = '/api/v1/orders/';
  static const List<double> _loadingSkeletonHeights = [100, 200, 120];

  // State variables
  bool _isLoading = false;
  OrderModel? _orderDetails;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchOrderDetailsFromApi(widget.orderId);
  }

  Future<void> _fetchOrderDetailsFromApi(dynamic orderId) async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await ApiClient.get('$_baseUri$orderId');
      if (response.statusCode == 200) {
        setState(() {
          _orderDetails = OrderModel.fromJson(response.data);
          _errorMessage = null;
        });
      } else {
        setState(() {
          _orderDetails = null;
          _errorMessage = 'orderLoadingFailed'.tr();
        });
        if (mounted) {
          errorSnackBar(context, _errorMessage!);
        }
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      setState(() {
        _orderDetails = null;
        _errorMessage = 'orderLoadingFailed'.tr();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteOrderFromApi(dynamic orderId) async {
    try {
      final response = await ApiClient.delete('$_baseUri$orderId');
      if (response.statusCode == 200) {
        successSnackBar(context, 'orderDeleteSuccess'.tr());
        context.read<ProductProvider>().fetchProducts();
        GoRouter.of(context).pop();
      } else {
        errorSnackBar(context, 'orderDeleteFailed'.tr());
      }
    } catch (e) {
      errorSnackBar(context, 'orderDeleteFailed'.tr(args: [e.toString()]));
    }
  }

  void _showDeleteConfirmationDialog(dynamic orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('orderDeleteConfirmationTitle'.tr()),
          content: Text('orderDeleteConfirmationMessage'.tr()),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('orderCancelButton'.tr()),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await _deleteOrderFromApi(orderId);
              },
              child: Text('orderDeleteButton'.tr()),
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
      title: 'orderDetailTitle'.tr(args: [widget.orderId.toString()]),
      actions: [
        _buildActionsDropDown(colorScheme),
      ],
      body: _isLoading
          ? _buildLoadingState()
          : _orderDetails == null
              ? _buildErrorState(colorScheme)
              : _buildResponsiveLayout(),
    );
  }

  Widget _buildResponsiveLayout() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ResponsiveUtils.isLargeScreen(context)
          ? OrderDetailDesktopLayout(
              orderDetails: _orderDetails!,
              orderId: widget.orderId,
              onDelete: _deleteOrderFromApi,
              showDeleteConfirmDialog: _showDeleteConfirmationDialog,
            )
          : OrderDetailMobileLayout(
              orderDetails: _orderDetails!,
              orderId: widget.orderId,
              onDelete: _deleteOrderFromApi,
              showDeleteConfirmDialog: _showDeleteConfirmationDialog,
            ),
    );
  }

  Widget _buildLoadingState() {
    return LoadingStateWidget(
      skeletonHeights: _loadingSkeletonHeights,
    );
  }

  Widget _buildErrorState(ColorScheme colorScheme) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: ErrorStateWidget(
          message: _errorMessage ?? 'orderNotFoundMessage'.tr(),
          onRetry: () => _fetchOrderDetailsFromApi(widget.orderId),
          retryText: 'orderRetryButton'.tr(),
        ),
      ),
    );
  }

  Widget _buildActionsDropDown(ColorScheme colorScheme) {
    return OrderActionsDropdown(
      onEdit: () => navigateTo(AppPaths.editOrder, extra: _orderDetails),
      onDelete: () => _showDeleteConfirmationDialog(widget.orderId),
      onShare: () => successSnackBar(context, 'orderShareProcessing'.tr()),
    );
  }
}
