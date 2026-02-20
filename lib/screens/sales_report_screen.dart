import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stocktaking/const/common.dart';
import 'package:stocktaking/controllers/sales_report_controller.dart';
import 'package:stocktaking/models/order_model.dart';
import 'package:stocktaking/screens/base_screen.dart';
import 'package:stocktaking/screens/order_detail_screen.dart';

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
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline),
          onPressed: () {
            salesReportController.exportToExcel();
            Get.defaultDialog(
              title: 'تفاصيل صافي الربح',
              titleStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
              contentPadding: const EdgeInsets.all(20.0),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${salesReportController.totalProfit}₪',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'نسبة الربح: ${salesReportController.profitPercentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 18,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7),
                    ),
                  ),
                ],
              ),
              confirm: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('موافق'),
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 12.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
            );
          },
          tooltip: 'عرض تفاصيل صافي الربح',
        ),
      ],
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          children: [
            _buildDateRangePicker(context),
            const SizedBox(height: 20),
            Expanded(child: _buildOrderList(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangePicker(BuildContext context) {
    return GetBuilder<SalesReportController>(
      builder: (controller) {
        return Flex(
          direction: Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTotalSales(context),
            const SizedBox(width: 10),
            Flexible(
              child: TextField(
                controller: controller.dateRangeController,
                decoration: InputDecoration(
                  labelText: 'تاريخ النطاق',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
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
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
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
                    controller.filterOrdersByDateRange();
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
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          '₪${totalSales.toStringAsFixed(1)}',
          style: TextStyle(
            fontSize: 12,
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
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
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
      String dayDate = DateFormat('yyyy-MM-dd').format(order.date);
      if (groupedOrders.containsKey(dayDate)) {
        groupedOrders[dayDate]!.add(order);
      } else {
        groupedOrders[dayDate] = [order];
      }
    }

    return ListView.builder(
      itemCount: groupedOrders.length + orders.length,
      // Account for the day splits
      itemBuilder: (context, index) {
        int currentIndex = 0;
        for (var entry in groupedOrders.entries) {
          if (currentIndex == index) {
            // Return the day split with the day's date
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: Text(
                DateFormat('yyyy-MM-dd').format(entry.value[0].date),
                style: TextStyle(
                  fontSize: 16,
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
              final cardColor = Colors.green.withOpacity(0.3);
              final isFullyPaid = order.paidAmount == order.totalPrice;

              return Card(
                color: isFullyPaid ? cardColor : Colors.red.withOpacity(0.3),
                elevation: 0,
                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: ListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formattedTime),
                      Expanded(child: Text(order.customerName ?? 'غير معروف')),
                      Text('₪${totalPrice.toStringAsFixed(1)}'),
                    ],
                  ),
                  onTap: () => Get.to(
                        () => OrderDetailScreen(orderId: order.id),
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
              final isFullyPaid = order.paidAmount == order.totalPrice;

              return DataRow(
                color: WidgetStateProperty.resolveWith<Color?>(
                  (states) {
                    if (states.contains(MaterialState.selected)) {
                      return Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1);
                    }
                    if (!isFullyPaid) {
                      return Colors.red.withOpacity(0.3);
                    }
                    return Colors.green.withOpacity(0.3);
                  },
                ),
                cells: [
                  DataCell(
                    Text(formattedDate),
                    onTap: () => Get.to(
                      () => OrderDetailScreen(orderId: order.id),
                    ),
                  ),
                  DataCell(Text(order.customerName ?? 'غير معروف')),
                  DataCell(Text('${order.products.length}')),
                  DataCell(Text('₪${totalPrice.toStringAsFixed(1)}')),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
