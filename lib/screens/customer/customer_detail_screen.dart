import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/customer/customer_form_screen.dart';
import 'package:mahaly/screens/order_detail_screen.dart';

class CustomerDetailScreen extends StatefulWidget {
  final CustomerModel customer;

  const CustomerDetailScreen({super.key, required this.customer});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  final CustomerController customerController = Get.find<CustomerController>();
  CustomerModel? customer;

  @override
  void initState() {
    super.initState();
    customer = widget.customer;
    customerController.getCustomerOrders(widget.customer.id);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return BaseScreen(
      title: 'تفاصيل الزبون',
      actions: [
        IconButton(
          icon: Icon(Icons.edit, color: colorScheme.primary),
          onPressed: () async {
            final result =
                await Get.to(() => CustomerFormScreen(customer: customer));
            if (result == 'updated') {
              final newCustomer =
                  await customerController.fetchCustomerDetails(customer!.id);
              if (newCustomer != null) {
                setState(() {
                  customer = newCustomer;
                });
              }
            }
          },
        ),
      ],
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCustomerInfo(context, colorScheme),
            const SizedBox(height: 24.0),
            Divider(
                color: colorScheme.onSurface.withOpacity(0.1), thickness: 1),
            const SizedBox(height: 16.0),
            _buildOrdersHeader(colorScheme),
            const SizedBox(height: 8.0),
            Expanded(child: _buildOrderList(colorScheme)),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerInfo(BuildContext context, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            customer!.name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 28.0,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8.0),
          GetBuilder<CustomerController>(
              id: 'orders_list',
              builder: (controller) {
                return ListView(
                  shrinkWrap: true,
                  children: [
                    Text(
                      'المبيعات: ₪${customerController.getTotalSales().toStringAsFixed(1)}',
                      style: TextStyle(
                        fontSize: 18.0,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    if (customerController.getTotalUnpaidAmount() > 0)
                      Text(
                        'إجمالي غير مدفوع: ₪${customerController.getTotalUnpaidAmount().toStringAsFixed(1)}',
                        style: TextStyle(
                          fontSize: 18.0,
                          color: colorScheme.error,
                        ),
                      ),
                  ],
                );
              }),
          const SizedBox(height: 8.0),
          Row(
            children: [
              Icon(Icons.phone, color: colorScheme.primary),
              const SizedBox(width: 8.0),
              Text(
                customer!.phoneNumber,
                style: TextStyle(
                  fontSize: 18.0,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersHeader(ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'الطلبات',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22.0,
            color: colorScheme.onSurface,
          ),
        ),
        IconButton(
          icon: Icon(Icons.refresh, color: colorScheme.primary),
          onPressed: () {
            customerController.getCustomerOrders(customer!.id);
          },
        ),
      ],
    );
  }

  Widget _buildOrderList(ColorScheme colorScheme) {
    return GetBuilder<CustomerController>(
      id: 'orders_list',
      builder: (controller) {
        if (controller.isLoadingCustomer) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.orders.isEmpty) {
          return _buildNoOrdersView(colorScheme);
        }

        return ListView.builder(
          itemCount: controller.orders.length,
          itemBuilder: (context, index) {
            final order = controller.orders[index];
            return _buildOrderItem(context, order, colorScheme);
          },
        );
      },
    );
  }

  Widget _buildOrderItem(
      BuildContext context, OrderModel order, ColorScheme colorScheme) {
    final formattedDate = DateFormat('yyyy-MM-dd').format(order.date);
    final unpaidAmount = order.totalPrice - order.paidAmount;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      elevation: 3.0,
      shadowColor: colorScheme.shadow,
      child: InkWell(
        borderRadius: BorderRadius.circular(16.0),
        onTap: () {
          Get.to(() => OrderDetailScreen(orderId: order.id));
        },
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20.0),
          leading: Icon(
            order.paidAmount == order.totalPrice
                ? Icons.check_circle
                : Icons.cancel,
            color: order.paidAmount == order.totalPrice
                ? Colors.green
                : Colors.red,
            size: 30.0,
          ),
          title: Text(
            formattedDate,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
              color: colorScheme.onSurface,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'المجموع: ₪${order.totalPrice.toStringAsFixed(1)}',
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.7),
                  fontSize: 16.0,
                ),
              ),
              if (unpaidAmount > 0)
                Text(
                  'غير مدفوع: ₪${unpaidAmount.toStringAsFixed(1)}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 16.0,
                  ),
                ),
            ],
          ),
          trailing: Icon(Icons.arrow_forward_ios, color: colorScheme.primary),
        ),
      ),
    );
  }

  Widget _buildNoOrdersView(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, color: colorScheme.primary, size: 48.0),
          const SizedBox(height: 12.0),
          Text(
            'لم يتم العثور على طلبات.',
            style: TextStyle(
              fontSize: 18.0,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
