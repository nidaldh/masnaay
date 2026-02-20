import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/screens/reports/sales_report/widgets/sales_filter_panel.dart';
import 'package:mahaly/screens/reports/sales_report/widgets/sales_analytics_panel.dart';
import 'package:mahaly/screens/reports/sales_report/utils/sales_report_utils.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';

/// Simplified mobile layout for sales report using modular widgets
class SalesReportMobileLayout extends StatefulWidget {
  final SalesReportProvider provider;

  const SalesReportMobileLayout({
    super.key,
    required this.provider,
  });

  @override
  State<SalesReportMobileLayout> createState() =>
      _SalesReportMobileLayoutState();
}

class _SalesReportMobileLayoutState extends State<SalesReportMobileLayout> {
  int _currentPage = 1; // Added pagination state
  int _rowsPerPage = 25; // Added rows per page state

  @override
  void initState() {
    super.initState();
    // Listen to provider changes to reset pagination when filters change
    widget.provider.addListener(_onProviderChanged);
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderChanged);
    super.dispose();
  }

  void _onProviderChanged() {
    // Reset to first page when filters change
    if (widget.provider.filtersChanged) {
      setState(() {
        _currentPage = 1;
      });
      // Reset the flag after handling the change
      widget.provider.resetFiltersChangedFlag();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildAnalyticsCard(context),
          _buildFiltersSection(context),
          _buildOrderList(context),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: SalesAnalyticsPanel(
          provider: widget.provider,
          orders: widget.provider.filteredOrders,
        ),
      ),
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: SalesFilterPanel(provider: widget.provider),
      ),
    );
  }

  Widget _buildOrderList(BuildContext context) {
    if (widget.provider.isLoading) {
      return SalesReportUtils.buildLoadingState(context);
    }

    if (widget.provider.errorMessage.isNotEmpty) {
      return SalesReportUtils.buildErrorState(context, widget.provider);
    }

    if (widget.provider.filteredOrders.isEmpty) {
      return SalesReportUtils.buildEmptyState(context);
    }

    final paginatedOrders = _getPaginatedOrders();

    return Column(
      children: [
        _buildOrdersList(context, paginatedOrders),
        if (widget.provider.filteredOrders.length > _rowsPerPage)
          _buildPaginationControls(),
      ],
    );
  }

  List<OrderModel> _getPaginatedOrders() {
    final orders = widget.provider.filteredOrders;
    final int startIndex = (_currentPage - 1) * _rowsPerPage;
    final int endIndex = startIndex + _rowsPerPage > orders.length
        ? orders.length
        : startIndex + _rowsPerPage;
    return orders.sublist(startIndex, endIndex);
  }

  Widget _buildOrdersList(BuildContext context, List<OrderModel> orders) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: orders.length,
      itemBuilder: (context, index) => _buildOrderCard(context, orders[index]),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: InkWell(
        onTap: () => SalesReportUtils.navigateToOrderDetails(context, order),
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with name and status
              Text(
                order.name ?? 'unknown'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // Details row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Date section
                  Text(
                    dateFormatter.format(order.date),
                    style: theme.textTheme.bodyMedium,
                  ),

                  // Amount section
                  Text(
                    numberFormatter.format(order.totalPrice),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaginationControls() {
    final int totalRows = widget.provider.filteredOrders.length;
    final int totalPages = (totalRows / _rowsPerPage).ceil();

    return PaginationControls(
      currentPage: _currentPage - 1,
      // Convert to 0-based index
      totalPages: totalPages,
      onPageChanged: (page) {
        // Add haptic feedback for mobile
        HapticFeedback.lightImpact();
        setState(() {
          _currentPage = page + 1; // Convert back to 1-based index
        });
      },
      rowsPerPage: _rowsPerPage,
      onRowsPerPageChanged: (newValue) {
        setState(() {
          _rowsPerPage = newValue;
          _currentPage = 1; // Reset to first page
        });
      },
      totalItems: totalRows,
      currentItemsCount: _getPaginatedOrders().length,
    );
  }
}
