import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/screens/sales/base_sales_report_screen.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales_report/summary_card.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class MobileSalesReportLayout extends StatefulWidget {
  final SalesReportProvider provider;

  const MobileSalesReportLayout({
    super.key,
    required this.provider,
  });

  @override
  State<MobileSalesReportLayout> createState() =>
      _MobileSalesReportLayoutState();
}

class _MobileSalesReportLayoutState extends State<MobileSalesReportLayout> {
  final ScrollController _scrollController = ScrollController();
  bool _isHeaderVisible = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    // If scrolled down more than 50 pixels, hide the header, otherwise show it
    if (_scrollController.offset > 50 && _isHeaderVisible) {
      setState(() {
        _isHeaderVisible = false;
      });
    } else if (_scrollController.offset <= 50 && !_isHeaderVisible) {
      setState(() {
        _isHeaderVisible = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header section that will be hidden on scroll
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: _isHeaderVisible ? null : 0,
          child: Column(
            spacing: Sizes.height_8,
            children: [
              _buildSummaryCard(context),
              _buildFiltersSection(context),
            ],
          ),
        ),
        // List section that will expand to fill space
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.zero,
            children: [
              _buildOrderList(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        final totalSales = provider.filteredOrders.fold<double>(
          0.0,
          (total, order) => total + order.totalPrice,
        );

        final paidSales = provider.filteredOrders
            .where((order) => order.unpaidAmount == 0)
            .fold<double>(0.0, (total, order) => total + order.totalPrice);

        final unpaidSales = totalSales - paidSales;

        return SalesReportSummaryCard(
          totalSales: totalSales,
          paidSales: paidSales,
          unpaidSales: unpaidSales,
          ordersCount: provider.filteredOrders.length,
        );
      },
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: provider.dateRangeController,
                    decoration: InputDecoration(
                      labelText: 'select_date_range'.tr(),
                      labelStyle: theme.textTheme.bodyMedium,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(Sizes.radius_10),
                      ),
                      prefixIcon: Icon(
                        Icons.calendar_today,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    readOnly: true,
                    onTap: () async {
                      await BaseSalesReportUtils.selectDateRange(
                          context, provider);
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildDatePresetButton(context, 'today'.tr(), () {
                    final today = DateTime.now();
                    provider.setDateRange(
                      DateTimeRange(
                        start: DateTime(today.year, today.month, today.day),
                        end: today,
                      ),
                    );
                    provider.fetchOrders();
                  }),
                  _buildDatePresetButton(context, 'this_week'.tr(), () {
                    final now = DateTime.now();
                    DateTime firstDayOfWeek;
                    if (now.weekday >= DateTime.friday) {
                      firstDayOfWeek = now.subtract(
                          Duration(days: now.weekday - DateTime.friday));
                    } else {
                      firstDayOfWeek = now.subtract(
                          Duration(days: now.weekday + (7 - DateTime.friday)));
                    }

                    provider.setDateRange(
                      DateTimeRange(
                        start: DateTime(firstDayOfWeek.year,
                            firstDayOfWeek.month, firstDayOfWeek.day),
                        end: now,
                      ),
                    );
                    provider.fetchOrders();
                  }),
                  _buildDatePresetButton(context, 'this_month'.tr(), () {
                    final now = DateTime.now();
                    provider.setDateRange(
                      DateTimeRange(
                        start: DateTime(now.year, now.month, 1),
                        end: now,
                      ),
                    );
                    provider.fetchOrders();
                  }),
                  _buildDatePresetButton(context, 'last_30_days'.tr(), () {
                    final now = DateTime.now();
                    provider.setDateRange(
                      DateTimeRange(
                        start: now.subtract(const Duration(days: 30)),
                        end: now,
                      ),
                    );
                    provider.fetchOrders();
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDatePresetButton(
      BuildContext context, String label, VoidCallback onTap) {
    return BaseSalesReportUtils.buildDatePresetButton(
      context,
      label,
      onTap,
    );
  }

  Widget _buildOrderList(BuildContext context) {
    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return BaseSalesReportUtils.buildLoadingState(context);
        }

        if (provider.errorMessage.isNotEmpty) {
          return BaseSalesReportUtils.buildErrorState(context, provider);
        }

        if (provider.filteredOrders.isEmpty) {
          return BaseSalesReportUtils.buildEmptyState(context);
        }

        return _buildMobileOrderList(provider);
      },
    );
  }

  Widget _buildMobileOrderList(SalesReportProvider provider) {
    List<OrderModel> orders = provider.filteredOrders;
    Map<String, List<OrderModel>> groupedOrders = {};

    // Group orders by day
    for (var order in orders) {
      String dayDate = dateFormatter.format(order.date);
      if (groupedOrders.containsKey(dayDate)) {
        groupedOrders[dayDate]!.add(order);
      } else {
        groupedOrders[dayDate] = [order];
      }
    }

    // Using builder for better performance
    return ListView.builder(
      itemCount: groupedOrders.entries.length,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      // Important: allow the ListView to size to its content
      itemBuilder: (context, index) {
        final entry = groupedOrders.entries.elementAt(index);
        final dayDate = entry.key;
        final dayOrders = entry.value;

        final daySalesTotal = dayOrders.fold<double>(
          0.0,
          (total, order) => total + order.totalPrice,
        );

        final theme = Theme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: Sizes.iconSize_20,
                        color: theme.colorScheme.primary,
                      ),
                      SizedBox(width: Sizes.width_8),
                      Text(
                        dayDate,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_8,
                      vertical: Sizes.paddingAll_5,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    child: Text(
                      numberFormatter.format(daySalesTotal),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ...dayOrders.map((order) => _buildOrderCard(context, order)),
            if (index < groupedOrders.entries.length - 1) Divider(),
          ],
        );
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);
    final formattedTime = DateFormat('HH:mm').format(order.date);
    final totalPrice = order.totalPrice;
    final isFullyPaid = order.unpaidAmount == 0;

    return Card(
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        side: BorderSide(
          color: isFullyPaid ? Colors.green.withOpacity(0.2) : Colors.red,
          width: 1,
        ),
      ),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        onTap: () =>
            BaseSalesReportUtils.navigateToOrderDetails(context, order),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_5),
          child: Row(
            children: [
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.name ?? 'unknown'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: Sizes.iconSize_14,
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                        SizedBox(width: Sizes.width_4),
                        Text(
                          formattedTime,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    numberFormatter.format(totalPrice),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  if (!isFullyPaid)
                    Text(
                      'remaining'.tr(
                          args: [numberFormatter.format(order.unpaidAmount)]),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.red,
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
}
