import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stocktaking/controllers/customer_controller.dart';
import 'package:stocktaking/models/order_model.dart';
import 'package:stocktaking/screens/base_screen.dart';
import 'package:stocktaking/widgets/customized_input_field.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  final CustomerController customerController = Get.put(CustomerController());

  OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    customerController.fetchOrderDetails(orderId);

    return BaseScreen(
      title: 'تفاصيل الطلب',
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: GetBuilder<CustomerController>(
          id: 'order_details',
          builder: (controller) {
            if (controller.isLoadingCustomer) {
              return const Center(child: CircularProgressIndicator());
            }

            final order = controller.selectedOrderDetails;
            if (order == null) {
              return Center(
                child: Text(
                  'لم يتم العثور على تفاصيل الطلب.',
                  style: TextStyle(
                    fontSize: 18.0,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              );
            }

            final formattedDate =
                DateFormat('yyyy-MM-dd – kk:mm').format(order.date);
            final products = order.products;
            final totalPrice = order.totalPrice;
            final totalDiscount = order.totalDiscount ?? 0.0;
            final paidAmount = order.paidAmount ?? 0.0;
            final remainingAmount = totalPrice - paidAmount;
            final transactions = order.transactions;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDecoratedCard(
                    children: [
                      _buildOrderDetailRow(
                        'الزبون:',
                        order.customerName ?? 'غير معروف',
                        colorScheme,
                      ),
                      _buildOrderDetailRow(
                        'التاريخ:',
                        formattedDate,
                        colorScheme,
                      ),
                      if (remainingAmount > 0) ...[
                        _buildOrderDetailRow(
                          'المبلغ المدفوع:',
                          '₪${paidAmount.toStringAsFixed(1)}',
                          colorScheme,
                        ),
                        _buildOrderDetailRow(
                          'المبلغ المتبقي:',
                          '₪${remainingAmount.toStringAsFixed(1)}',
                          colorScheme,
                          color: colorScheme.error,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildProductList(products, colorScheme),
                  const SizedBox(height: 16),
                  _buildDecoratedCard(
                    children: [
                      if (totalDiscount > 0)
                        _buildSummaryRow(
                          'الخصم',
                          '₪${totalDiscount.toStringAsFixed(1)}',
                          colorScheme.error,
                        ),
                      _buildSummaryRow(
                        'المجموع',
                        '₪${totalPrice.toStringAsFixed(1)}',
                        colorScheme.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildTransactionsSection(
                    context,
                    transactions,
                    colorScheme,
                    remainingAmount,
                    orderId,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildOrderDetailRow(
      String label, String value, ColorScheme colorScheme,
      {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color ?? colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(List<OrderProduct> products, ColorScheme colorScheme) {
    return _buildDecoratedCard(
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'الاصناف',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        ...products.map((product) {
          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                title: Text(
                  product.name,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: Text(
                  '${product.quantity} × ₪${product.price.toStringAsFixed(1)}',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 16,
                  ),
                ),
              ),
              const Divider(thickness: 1, color: Colors.grey),
            ],
          );
        })
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, Color color) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 0),
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      trailing: Text(
        value,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildTransactionsSection(
      BuildContext context,
      List<dynamic> transactions,
      ColorScheme colorScheme,
      num remainingAmount,
      String orderId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'الدفعات',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (remainingAmount > 0)
              ElevatedButton.icon(
                onPressed: () => _addTransaction(context, orderId),
                icon: const Icon(Icons.add),
                label: const Text('إضافة دفعة'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _buildDecoratedCard(
          children: transactions.map((transaction) {
            return Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                  title: Text(
                    DateFormat('dd-M-yyyy').format(transaction.date.toDate()),
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontSize: 16,
                    ),
                  ),
                  trailing: Text(
                    '₪${transaction.paidAmount.toStringAsFixed(1)}',
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontSize: 16,
                    ),
                  ),
                ),
                const Divider(thickness: 1, color: Colors.grey),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDecoratedCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(children: children),
    );
  }

  void _addTransaction(BuildContext context, String orderId) {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final CustomerController customerController =
        Get.find<CustomerController>();
    final order = customerController.selectedOrderDetails;
    final remainingAmount = order!.totalPrice - (order.paidAmount ?? 0.0);
    String? amountError;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('إضافة معاملة'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomizedInputField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    labelText: 'المبلغ',
                    errorText: amountError,
                  ),
                  const SizedBox(height: 20),
                  CustomizedInputField(
                    controller: dateController,
                    labelText: 'التاريخ',
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (pickedDate != null) {
                        dateController.text =
                            DateFormat('yyyy-MM-dd').format(pickedDate);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final double? amount =
                        double.tryParse(amountController.text);
                    final DateTime? date =
                        DateFormat('yyyy-MM-dd').parse(dateController.text);

                    if (amount != null && date != null) {
                      if (amount > 0 && amount <= remainingAmount) {
                        await customerController.addTransaction(
                          orderId,
                          amount,
                          date,
                          order.customerId!,
                        );
                        Navigator.of(context).pop();
                      } else {
                        setState(() {
                          amountError =
                              'يجب أن يكون المبلغ أقل من أو يساوي المبلغ المتبقي.';
                        });
                      }
                    } else {
                      setState(() {
                        amountError = 'يرجى إدخال مبلغ ';
                      });
                    }
                  },
                  child: const Text('إضافة'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
