// filepath: /Users/nidaldh98/code/flutter/stocktaking/lib/screens/sales/base_sales_report_screen.dart
import 'package:flutter/material.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/responsive_layout.dart';
import 'package:mahaly/screens/reports/products_sales_report/desktop_sales_report_layout.dart';
import 'package:mahaly/screens/reports/products_sales_report/mobile_sales_report_layout.dart';
import 'package:mahaly/utils/sizes.dart';

abstract class BaseSalesReportUtils {
  /// Opens order details page
  static void navigateToOrderDetails(BuildContext context, OrderModel order) {
    navigateTo(
      '/order/${order.id}', // navigateTo uses paths, not named routes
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
            'لا توجد مبيعات خلال الفترة المحددة',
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
          Text('جاري تحميل البيانات...'),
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
            label: Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  /// Build date preset button
  static Widget buildDatePresetButton(
      BuildContext context, String label, VoidCallback onTap) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(left: Sizes.paddingAll_8),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              Theme.of(context).colorScheme.surfaceContainerHighest,
          foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.paddingAll_12,
            vertical: Sizes.paddingAll_8,
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge,
        ),
      ),
    );
  }
}

class BaseSalesReportScreen extends StatefulWidget {
  const BaseSalesReportScreen({super.key});

  @override
  _BaseSalesReportScreenState createState() => _BaseSalesReportScreenState();
}

class _BaseSalesReportScreenState extends State<BaseSalesReportScreen> {
  late SalesReportProvider provider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider = Provider.of<SalesReportProvider>(context, listen: false);
      provider.fetchOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    provider = Provider.of<SalesReportProvider>(context);
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'تقرير المبيعات',
      paddingTop: true,
      body: ResponsiveLayout(
        mobileBody: MobileSalesReportLayout(provider: provider),
        desktopBody: DesktopSalesReportLayout(provider: provider),
      ),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () {
            provider.fetchOrders();
          },
          backgroundColor: theme.colorScheme.primary,
          child: const Icon(Icons.refresh, color: Colors.white),
        )
      ],
    );
  }
}
