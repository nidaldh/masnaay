import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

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
            final result = await router.push(
              '/customer-form',
              extra: customer,
            );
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
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Sizes.height_10,
          children: [
            _buildCustomerInfo(context, colorScheme),
            Divider(
              color: colorScheme.onSurface.withOpacity(0.1),
              thickness: Sizes.size_1,
            ),
            //add button to go to add payment screen
            Flex(
              direction: Axis.horizontal,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: Sizes.width_10,
              children: [
                Flexible(child: _buildAddPaymentButton(context, colorScheme)),
                Flexible(child: _buildPaymenstButton(context, colorScheme)),
              ],
            ),
            _buildOrdersHeader(colorScheme),
            Expanded(child: _buildOrderList(colorScheme)),
          ],
        ),
      ),
    );
  }

  Widget _buildAddPaymentButton(BuildContext context, ColorScheme colorScheme) {
    return ElevatedButton.icon(
      onPressed: () {
        router.push(
          '/add-payment',
          extra: {
            'customer': customer!,
            'unpaidAmount': customer!.debt,
          },
        );
      },
      icon: Icon(Icons.add),
      label: Text('إضافة دفعة'),
      style: ElevatedButton.styleFrom(
        // primary: colorScheme.secondary,
        // onPrimary: colorScheme.onSecondary,
        minimumSize: Size(double.infinity, Sizes.height_50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
      ),
    );
  }

  Widget _buildPaymenstButton(BuildContext context, ColorScheme colorScheme) {
    return ElevatedButton.icon(
      onPressed: () {
        router.pushNamed(
          'customer-payments',
          pathParameters: {
            'customerId': customer!.id.toString(),
          },
        );
      },
      icon: Icon(Icons.list),
      label: Text(' الدفعات'),
      style: ElevatedButton.styleFrom(
        // primary: colorScheme.secondary,
        // onPrimary: colorScheme.onSecondary,
        minimumSize: Size(double.infinity, Sizes.height_50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
      ),
    );
  }

  Widget _buildCustomerInfo(BuildContext context, ColorScheme colorScheme) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.2),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(Sizes.offset_2, Sizes.offset_2),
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
              fontSize: Sizes.textSize_20,
              color: colorScheme.onSurface,
            ),
          ),
          GetBuilder<CustomerController>(
            id: 'orders_list',
            builder: (controller) {
              return ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  Text(
                    'المشتريات: ₪${customerController.getTotalSales().toStringAsFixed(1)}',
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  if (customer!.debt > 0)
                    Text(
                      'إجمالي غير مدفوع: ₪${customer!.debt.toStringAsFixed(1)}',
                      style: TextStyle(
                        fontSize: Sizes.textSize_14,
                        color: colorScheme.error,
                      ),
                    ),
                ],
              );
            },
          ),
          Row(
            children: [
              Icon(Icons.phone, color: colorScheme.primary),
              Text(
                customer!.phoneNumber,
                style: TextStyle(
                  fontSize: Sizes.textSize_14,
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
            fontSize: Sizes.textSize_18,
            color: colorScheme.onSurface,
          ),
        ),
        IconButton(
          icon: Icon(Icons.refresh, color: colorScheme.primary),
          onPressed: () async {
            final newCustomer =
                await customerController.fetchCustomerDetails(customer!.id);
            if (newCustomer != null) {
              setState(() {
                customer = newCustomer;
              });
            }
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
    final formattedDate = dateFormatter.format(order.date);

    return Card(
      margin: EdgeInsets.symmetric(vertical: Sizes.vertical_5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      shadowColor: colorScheme.shadow,
      child: InkWell(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
        onTap: () {
          router.pushNamed(
            'order',
            pathParameters: {
              'id': order.id.toString(),
            },
          );
        },
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_25),
          title: Text(
            formattedDate,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: Sizes.textSize_14,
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
                  fontSize: Sizes.textSize_14,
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
        spacing: Sizes.height_10,
        children: [
          Icon(
            Icons.info_outline,
            color: colorScheme.primary,
            size: Sizes.iconSize_43,
          ),
          Text(
            'لم يتم العثور على طلبات.',
            style: TextStyle(
              fontSize: Sizes.textSize_18,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
