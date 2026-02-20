import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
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
        _buildActionsDropDown(colorScheme),
      ],
      body: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Sizes.height_10,
          children: [
            _buildCustomerInfo(context, colorScheme),
            Divider(
              color: colorScheme.onSurface.withValues(alpha: 0.1),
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
            color: colorScheme.shadow.withValues(alpha: 0.2),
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
                    'المشتريات:${numberFormatter.format(controller.getTotalSales())}',
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  if (customer!.debt > 0)
                    Text(
                      'إجمالي غير مدفوع: ${numberFormatter.format(customer!.debt)}',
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
                  color: colorScheme.onSurface.withValues(alpha: 0.7),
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

        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: DataTable(
            headingRowColor: MaterialStateColor.resolveWith(
              (states) => colorScheme.primary.withOpacity(0.1),
            ),
            columns: [
              DataColumn(label: Text('التاريخ')),
              DataColumn(label: Text('المجموع')),
              DataColumn(label: Text('الإجراءات')),
            ],
            rows: List<DataRow>.generate(
              controller.orders.length,
              (index) {
                final order = controller.orders[index];
                final formattedDate = dateFormatter.format(order.date);
                return DataRow(
                  color: WidgetStateColor.resolveWith(
                    (states) => index.isEven
                        ? colorScheme.surface.withAlpha(10)
                        : Colors.grey.withAlpha(30),
                  ),
                  cells: [
                    DataCell(Text(formattedDate)),
                    DataCell(Text(numberFormatter.format(order.totalPrice))),
                    DataCell(
                      IconButton(
                        icon: Icon(Icons.info_outline_rounded,
                            color: colorScheme.primary),
                        onPressed: () {
                          router.pushNamed(
                            'order',
                            pathParameters: {
                              'id': order.id.toString(),
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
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
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsDropDown(colorScheme) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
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
            break;
          case 'refresh':
            final newCustomer =
                await customerController.fetchCustomerDetails(customer!.id);
            if (newCustomer != null) {
              setState(() {
                customer = newCustomer;
              });
            }
            customerController.getCustomerOrders(customer!.id);
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              Text('تعديل'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'refresh',
          child: Row(
            children: [
              Icon(Icons.refresh, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              Text('تحديث'),
            ],
          ),
        ),
      ],
    );
  }
}
