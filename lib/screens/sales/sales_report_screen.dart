import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/const/common.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/sales_report_controller.dart';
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
  final salesReportController = Get.put(SalesReportController());

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'تقرير المبيعات',
      paddingTop: true,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_10),
        child: Column(
          children: [
            _buildDateRangePicker(context),
            SizedBox(height: Sizes.height_3),
            Expanded(child: _buildOrderList(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangePicker(BuildContext context) {
    return GetBuilder<SalesReportController>(
      initState: (_) {
        salesReportController.setDefaultDateRange();
        salesReportController.fetchOrders();
      },
      builder: (controller) {
        return Flex(
          direction: Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTotalSales(context),
            SizedBox(width: Sizes.width_10),
            Flexible(
              child: TextField(
                controller: controller.dateRangeController,
                decoration: InputDecoration(
                  labelText: 'تاريخ النطاق',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  suffixIcon: Icon(
                    Icons.calendar_today,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                readOnly: true,
                onTap: () async {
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
                    controller.setDateRange(pickedDateRange);
                    controller.fetchOrders();
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTotalSales(BuildContext context) {
    return GetBuilder<SalesReportController>(builder: (controller) {
      final totalSales = controller.filteredOrders.fold<double>(
        0.0,
        (total, order) => total + order.totalPrice,
      );
      return Container(
        padding: EdgeInsets.all(Sizes.paddingAll_8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(Sizes.radius_10),
          boxShadow: [
            BoxShadow(
              color:
                  Theme.of(context).colorScheme.shadow.withValues(alpha: 0.2),
              blurRadius: Sizes.radius_8,
              offset: Offset(0, Sizes.offset_2),
            ),
          ],
        ),
        child: Text(
          numberFormatter.format(totalSales),
          style: TextStyle(
            fontSize: Sizes.textSize_12,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    });
  }

  Widget _buildOrderList(BuildContext context) {
    final isMobile = isMobileDevice(context);

    return GetBuilder<SalesReportController>(
      builder: (controller) {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Text(
              controller.errorMessage,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          );
        }
        if (controller.filteredOrders.isEmpty) {
          return Center(
            child: Text(
              'لا توجد مبيعات.',
              style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7)),
            ),
          );
        }

        return isMobile
            ? _buildMobileOrderList(controller)
            : _buildDesktopOrderList(controller);
      },
    );
  }

  Widget _buildMobileOrderList(SalesReportController controller) {
    List<OrderModel> orders = controller.filteredOrders;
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

    return ListView.builder(
      itemCount: groupedOrders.length + orders.length,
      itemBuilder: (context, index) {
        int currentIndex = 0;
        for (var entry in groupedOrders.entries) {
          if (currentIndex == index) {
            // Return the day split with the day's date
            return Padding(
              padding: EdgeInsets.symmetric(
                  vertical: Sizes.paddingAll_8,
                  horizontal: Sizes.paddingAll_16),
              child: Text(
                dateFormatter.format(entry.value[0].date),
                style: TextStyle(
                  fontSize: Sizes.textSize_16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            );
          }

          currentIndex += 1;
          for (var order in entry.value) {
            if (currentIndex == index) {
              final formattedTime = DateFormat('HH:mm').format(order.date);
              final totalPrice = order.totalPrice;
              final cardColor = Colors.green.withValues(alpha: 0.3);
              final isFullyPaid = order.unpaidAmount == 0;

              return Card(
                color:
                    isFullyPaid ? cardColor : Colors.red.withValues(alpha: 0.3),
                elevation: 0,
                margin: EdgeInsets.symmetric(
                    vertical: Sizes.paddingAll_8,
                    horizontal: Sizes.paddingAll_16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                ),
                child: ListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formattedTime),
                      Expanded(child: Text(order.customerName ?? 'غير معروف')),
                      Text(numberFormatter.format(totalPrice)),
                    ],
                  ),
                  onTap: () => router.pushNamed(
                    'order',
                    pathParameters: {
                      'id': order.id.toString(),
                    },
                  ),
                ),
              );
            }
            currentIndex += 1;
          }
        }
        return const SizedBox.shrink(); // Fallback for edge case
      },
    );
  }

  Widget _buildDesktopOrderList(SalesReportController controller) {
    return ListView(
      shrinkWrap: true,
      children: [
        DataTable(
          columns: const [
            DataColumn(label: Text('تاريخ')),
            DataColumn(label: Text('الزبون')),
            DataColumn(label: Text('عدد المنتجات')),
            DataColumn(label: Text('السعر الإجمالي')),
          ],
          rows: List<DataRow>.generate(
            controller.filteredOrders.length,
            (index) {
              final order = controller.filteredOrders[index];
              final formattedDate =
                  DateFormat('yyyy-MM-dd – kk:mm').format(order.date);
              final totalPrice = order.totalPrice;
              final isFullyPaid = order.unpaidAmount == 0;

              return DataRow(
                color: WidgetStateProperty.resolveWith<Color?>(
                  (states) {
                    if (states.contains(WidgetState.selected)) {
                      return Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.1);
                    }
                    if (!isFullyPaid) {
                      return Colors.red.withValues(alpha: 0.3);
                    }
                    return Colors.green.withValues(alpha: 0.3);
                  },
                ),
                cells: [
                  DataCell(
                    Text(formattedDate),
                    onTap: () => router.push('/order/${order.id}'),
                  ),
                  DataCell(Text(order.customerName ?? 'غير معروف')),
                  DataCell(Text('${order.products?.length}')),
                  DataCell(Text(numberFormatter.format(totalPrice))),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
