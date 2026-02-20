import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stocktaking/const/common.dart';
import 'package:stocktaking/controllers/sales_report_controller.dart';
import 'package:stocktaking/models/order_model.dart';
import 'package:stocktaking/screens/base_screen.dart';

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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          children: [
            _buildDateRangePicker(),
            const SizedBox(height: 20),
            Expanded(child: _buildOrderList()),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangePicker() {
    return GetBuilder<SalesReportController>(
      builder: (controller) {
        return Flex(
          direction: isMobileDevice(context) ? Axis.vertical : Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTotalSales(),
            Flexible(
              child: TextField(
                controller: controller.dateRangeController,
                decoration: const InputDecoration(
                  labelText: 'تاريخ النطاق',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () async {
                  DateTimeRange? pickedDateRange = await showDateRangePicker(
                    context: context,
                    initialDateRange: DateTimeRange(
                      start: controller.startDate ?? DateTime.now(),
                      end: controller.endDate ?? DateTime.now(),
                    ),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDateRange != null) {
                    controller.setDateRange(pickedDateRange);
                  }
                  controller.filterOrdersByDateRange();
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTotalSales() {
    return GetBuilder<SalesReportController>(builder: (salesReportController) {
      final totalSales = salesReportController.filteredOrders.fold<double>(
        0.0,
        (total, order) => total + order.totalPrice,
      );
      return Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'المبلغ الإجمالي:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              '₪${totalSales.toStringAsFixed(1)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildOrderList() {
    final isMobile = isMobileDevice(context);

    return GetBuilder<SalesReportController>(
      builder: (salesReportController) {
        if (salesReportController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (salesReportController.errorMessage.isNotEmpty) {
          return Center(child: Text(salesReportController.errorMessage));
        }
        if (salesReportController.filteredOrders.isEmpty) {
          return const Center(child: Text('لا توجد مبيعات.'));
        }

        if (isMobile) {
          return ListView.builder(
            itemCount: salesReportController.filteredOrders.length,
            itemBuilder: (context, index) {
              final order = salesReportController.filteredOrders[index];
              final formattedDate =
                  DateFormat('yyyy-MM-dd – kk:mm').format(order.date);
              final totalPrice = order.totalPrice;
              final productCount = order.products.length;
              final cardColor =
                  index % 2 == 0 ? Colors.grey.withOpacity(0.1) : Colors.white;
              return Card(
                color: cardColor,
                // margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 2,
                child: ListTile(
                  title: Text('التاريخ: $formattedDate'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('عدد المنتجات: $productCount'),
                      Text(
                          'المبلغ الإجمالي: ₪${totalPrice.toStringAsFixed(1)}'),
                    ],
                  ),
                  onTap: () => _showOrderDetails(order),
                ),
              );
            },
          );
        } else {
          return ListView(
            shrinkWrap: true,
            children: [
              DataTable(
                columns: const [
                  DataColumn(label: Text('تاريخ')),
                  DataColumn(label: Text('عدد المنتجات')),
                  DataColumn(label: Text('السعر الإجمالي')),
                ],
                rows: List<DataRow>.generate(
                  salesReportController.filteredOrders.length,
                  (index) {
                    final order = salesReportController.filteredOrders[index];
                    final formattedDate =
                        DateFormat('yyyy-MM-dd – kk:mm').format(order.date);
                    final totalPrice = order.totalPrice;
                    final rowColor = index % 2 == 0
                        ? WidgetStateProperty.all(Colors.grey.withOpacity(0.1))
                        : WidgetStateProperty.all(Colors.white);

                    return DataRow(
                      color: rowColor,
                      cells: [
                        DataCell(Text(formattedDate),
                            onTap: () => _showOrderDetails(order)),
                        DataCell(Text('${order.products.length}')),
                        DataCell(Text('$totalPrice شيكل')),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        }
      },
    );
  }

  void _showOrderDetails(OrderModel order) {
    final formattedDate = DateFormat('yyyy-MM-dd – kk:mm').format(order.date);
    final products = order.products;
    final totalPrice = order.totalPrice;
    final totalDiscount = order.totalDiscount ?? 0.0;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تفاصيل الطلب - $formattedDate',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              ...products.map(
                (product) => ListTile(
                  title: Text(
                    product['name'],
                    style: const TextStyle(color: Colors.green, fontSize: 16),
                  ),
                  trailing: Text(
                    '${product['quantity']} × ₪${product['price'].toStringAsFixed(1)}',
                    style: const TextStyle(color: Colors.green, fontSize: 16),
                  ),
                ),
              ),
              ListTile(
                title: const Text(
                  'الخصم',
                  style: TextStyle(color: Colors.green, fontSize: 16),
                ),
                trailing: Text(
                  '₪${totalDiscount.toStringAsFixed(1)}',
                  style: const TextStyle(color: Colors.green, fontSize: 16),
                ),
              ),
              const Divider(),
              ListTile(
                title: const Text(
                  'الإجمالي',
                  style: TextStyle(color: Colors.green, fontSize: 16),
                ),
                trailing: Text(
                  '₪${totalPrice.toStringAsFixed(1)}',
                  style: const TextStyle(color: Colors.green, fontSize: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
