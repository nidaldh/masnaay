import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/const/router.dart';

/// Utility class containing all business logic and helper methods for sales reports
class SalesReportUtils {
  /// Opens order details page
  static void navigateToOrderDetails(BuildContext context, OrderModel order) {
    navigateTo(
      '/order/${order.id}',
    );
  }

  /// Handles date range selection
  static Future<void> selectDateRange(
      BuildContext context, SalesReportProvider provider) async {
    DateTimeRange? pickedDateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
              onPrimary: Colors.white,
              surface: Theme.of(context).colorScheme.surface,
              onSurface: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickedDateRange != null) {
      provider.setDateRange(pickedDateRange);
      provider.fetchOrders();
    }
  }

  /// Builds widget for empty state
  static Widget buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long,
            size: Sizes.iconSize_40,
            color: Theme.of(context).colorScheme.onSurface.withAlpha(40),
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'noSalesInPeriod'.tr(),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(70),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds widget for loading state
  static Widget buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: Sizes.height_16),
          Text('loadingData'.tr()),
        ],
      ),
    );
  }

  /// Builds widget for error state
  static Widget buildErrorState(
      BuildContext context, SalesReportProvider provider) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: Sizes.iconSize_40,
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            provider.errorMessage,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_16),
          ElevatedButton.icon(
            onPressed: () => provider.fetchOrders(),
            icon: Icon(Icons.refresh),
            label: Text('retry'.tr()),
          ),
        ],
      ),
    );
  }

  /// Calculates sales summary data
  static Map<String, dynamic> calculateSalesSummary(List<OrderModel> orders) {
    final totalSales = orders.fold<double>(
      0.0,
      (total, order) => total + order.totalPrice,
    );

    final paidSales = orders.fold<double>(
        0.0, (total, order) => total + order.totalPrice - order.unpaidAmount);

    final unpaidSales = totalSales - paidSales;

    return {
      'totalSales': totalSales,
      'paidSales': paidSales,
      'unpaidSales': unpaidSales,
      'ordersCount': orders.length,
    };
  }

  /// Formats order status for display
  static String formatOrderStatus(OrderModel order) {
    if (order.unpaidAmount == 0) {
      return 'paid'.tr();
    } else if (order.unpaidAmount == order.totalPrice) {
      return 'unpaid'.tr();
    }
    return 'partiallyPaid'.tr();
  }

  /// Gets color for order status
  static Color getStatusColor(OrderModel order) {
    if (order.unpaidAmount == 0) {
      return Colors.green;
    } else if (order.unpaidAmount == order.totalPrice) {
      return Colors.red;
    }
    return Colors.orange;
  }

  /// Validates date range
  static bool isValidDateRange(DateTime? startDate, DateTime? endDate) {
    if (startDate == null || endDate == null) return false;
    return startDate.isBefore(endDate) || startDate.isAtSameMomentAs(endDate);
  }

  /// Formats date range for display
  static String formatDateRange(DateTime? startDate, DateTime? endDate) {
    if (!isValidDateRange(startDate, endDate)) return '';
    return '${startDate!.day}/${startDate.month}/${startDate.year} - ${endDate!.day}/${endDate.month}/${endDate.year}';
  }
}
