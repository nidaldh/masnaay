import 'package:flutter/material.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/common.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  _SalesReportScreenState createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  late SalesReportProvider provider;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider = Provider.of<SalesReportProvider>(context, listen: false);
      provider.fetchOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    provider = Provider.of<SalesReportProvider>(context);
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'تقرير المبيعات',
      paddingTop: true,
      body: Column(
        spacing: Sizes.paddingAll_16,
        children: [
          _buildSummaryCard(context),
          _buildFiltersSection(context),
          Expanded(
            child: _buildOrderList(context),
          ),
        ],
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

  Widget _buildSummaryCard(BuildContext context) {
    final theme = Theme.of(context);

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

        return Card(
          elevation: Sizes.elevation_3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.bar_chart, color: theme.colorScheme.primary),
                    SizedBox(width: Sizes.width_8),
                    Text(
                      'ملخص المبيعات',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${provider.filteredOrders.length} طلب',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                Divider(height: Sizes.height_25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem(
                      context: context,
                      icon: Icons.attach_money,
                      label: 'مجموع المبيعات',
                      value: numberFormatter.format(totalSales),
                      color: theme.colorScheme.primary,
                    ),
                    _buildSummaryItem(
                      context: context,
                      icon: Icons.check_circle,
                      label: 'المبيعات المسددة',
                      value: numberFormatter.format(paidSales),
                      color: Colors.green,
                    ),
                    _buildSummaryItem(
                      context: context,
                      icon: Icons.warning,
                      label: 'المبيعات غير المسددة',
                      value: numberFormatter.format(unpaidSales),
                      color: Colors.red,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
        SizedBox(height: Sizes.height_5),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: provider.dateRangeController,
                    decoration: InputDecoration(
                      labelText: 'اختيار الفترة الزمنية',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(Sizes.radius_10),
                      ),
                      prefixIcon: Icon(
                        Icons.calendar_today,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    readOnly: true,
                    onTap: () async {
                      DateTimeRange? pickedDateRange =
                          await showDateRangePicker(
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
                                onSurface:
                                    Theme.of(context).colorScheme.onSurface,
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
                  _buildDatePresetButton(context, 'اليوم', () {
                    final today = DateTime.now();
                    provider.setDateRange(
                      DateTimeRange(
                        start: DateTime(today.year, today.month, today.day),
                        end: today,
                      ),
                    );
                    provider.fetchOrders();
                  }),
                  _buildDatePresetButton(context, 'هذا الأسبوع', () {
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
                  _buildDatePresetButton(context, 'هذا الشهر', () {
                    final now = DateTime.now();
                    provider.setDateRange(
                      DateTimeRange(
                        start: DateTime(now.year, now.month, 1),
                        end: now,
                      ),
                    );
                    provider.fetchOrders();
                  }),
                  _buildDatePresetButton(context, 'آخر 30 يوم', () {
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
    return Padding(
      padding: EdgeInsets.only(left: Sizes.paddingAll_8),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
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
        child: Text(label),
      ),
    );
  }

  Widget _buildOrderList(BuildContext context) {
    final isMobile = isMobileDevice(context);

    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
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

        if (provider.errorMessage.isNotEmpty) {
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

        if (provider.filteredOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.receipt_long,
                  size: Sizes.iconSize_40,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                ),
                SizedBox(height: Sizes.height_16),
                Text(
                  'لا توجد مبيعات خلال الفترة المحددة',
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
                ),
              ],
            ),
          );
        }

        return isMobile
            ? _buildMobileOrderList(provider)
            : _buildDesktopOrderList(provider);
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
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
      itemCount: groupedOrders.entries.length,
      itemBuilder: (context, index) {
        final entry = groupedOrders.entries.elementAt(index);
        final dayDate = entry.key;
        final dayOrders = entry.value;

        final daySalesTotal = dayOrders.fold<double>(
          0.0,
          (total, order) => total + order.totalPrice,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: Sizes.iconSize_20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      SizedBox(width: Sizes.width_8),
                      Text(
                        dayDate,
                        style: TextStyle(
                          fontSize: Sizes.textSize_16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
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
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    child: Text(
                      numberFormatter.format(daySalesTotal),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                        fontSize: Sizes.textSize_12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ...dayOrders
                .map((order) => _buildOrderCard(context, order))
                .toList(),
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
        onTap: () => router.pushNamed(
          'order',
          pathParameters: {'id': order.id.toString()},
        ),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_12),
          child: Row(
            children: [
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName ?? 'غير معروف',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                        SizedBox(width: 4),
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
                      'متبقي: ${numberFormatter.format(order.unpaidAmount)}',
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

  Widget _buildDesktopOrderList(SalesReportProvider provider) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
          child: PaginatedDataTable(
            header: Text(
              'قائمة المبيعات',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            rowsPerPage: 10,
            showCheckboxColumn: false,
            columns: [
              DataColumn(label: Text('رقم الطلب')),
              DataColumn(label: Text('التاريخ')),
              DataColumn(label: Text('الزبون')),
              DataColumn(label: Text('عدد المنتجات')),
              DataColumn(label: Text('مجموع السعر')),
              DataColumn(label: Text('الحالة')),
              DataColumn(label: Text('الإجراءات')),
            ],
            source: _OrderDataSource(
              context: context,
              orders: provider.filteredOrders,
              onTap: (OrderModel order) {
                router.pushNamed(
                  'order',
                  pathParameters: {'id': order.id.toString()},
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderDataSource extends DataTableSource {
  final BuildContext context;
  final List<OrderModel> orders;
  final Function(OrderModel) onTap;

  _OrderDataSource({
    required this.context,
    required this.orders,
    required this.onTap,
  });

  @override
  DataRow getRow(int index) {
    final order = orders[index];
    final isFullyPaid = order.unpaidAmount == 0;
    final formattedDate = DateFormat('yyyy-MM-dd – HH:mm').format(order.date);

    return DataRow(
      onSelectChanged: (_) => onTap(order),
      cells: [
        DataCell(Text('#${order.id}')),
        DataCell(Text(formattedDate)),
        DataCell(Text(order.customerName ?? 'غير معروف')),
        DataCell(Text('${order.products?.length ?? 0}')),
        DataCell(Text(numberFormatter.format(order.totalPrice))),
        DataCell(
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_8,
              vertical: Sizes.paddingAll_5,
            ),
            decoration: BoxDecoration(
              color: isFullyPaid
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Sizes.radius_16),
            ),
            child: Text(
              isFullyPaid ? 'مسدد' : 'غير مسدد',
              style: TextStyle(
                color: isFullyPaid ? Colors.green : Colors.red,
                fontSize: Sizes.textSize_12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.visibility, size: Sizes.iconSize_20),
                onPressed: () => onTap(order),
                tooltip: 'عرض',
              ),
              // IconButton(
              //   icon: Icon(Icons.print, size: Sizes.iconSize_20),
              //   onPressed: () {
              //     // Implement print functionality
              //   },
              //   tooltip: 'طباعة',
              // ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => orders.length;

  @override
  int get selectedRowCount => 0;
}
