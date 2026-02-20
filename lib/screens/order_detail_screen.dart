import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class OrderDetailScreen extends StatefulWidget {
  final dynamic orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool isLoading = false;
  OrderModel? orderDetails;

  @override
  void initState() {
    super.initState();
    fetchOrderDetailsFromApi(widget.orderId);
  }

  Future<void> fetchOrderDetailsFromApi(dynamic orderId) async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await ApiService().getRequest('/api/orders/$orderId');
      if (response.statusCode == 200) {
        setState(() {
          orderDetails = OrderModel.fromJson(response.data);
        });
      } else {
        setState(() {
          orderDetails = null;
        });
        Get.snackbar('Error', 'Failed to fetch order details');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      setState(() {
        orderDetails = null;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> deleteOrderFromApi(dynamic orderId) async {
    try {
      final response = await ApiService().deleteRequest('/api/orders/$orderId');
      if (response.statusCode == 200) {
        Get.snackbar('نجاح', 'تم حذف الطلب بنجاح');
        Get.find<ProductController>().refreshProducts();
        Navigator.of(context).pop(); // Go back to the previous screen
      } else {
        Get.snackbar('خطأ', 'فشل في حذف الطلب');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء حذف الطلب: $e');
    }
  }

  void _showDeleteConfirmationDialog(BuildContext context, dynamic orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text('هل أنت متأكد أنك تريد حذف هذا الطلب؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await deleteOrderFromApi(orderId);
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return BaseScreen(
      title: 'تفاصيل الطلب',
      actions: [
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () =>
              _showDeleteConfirmationDialog(context, widget.orderId),
        ),
      ],
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : orderDetails == null
                ? Center(
                    child: Text(
                      'لم يتم العثور على تفاصيل الطلب.',
                      style: TextStyle(
                        fontSize: 18.0,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDecoratedCard(
                          children: [
                            _buildOrderDetailRow(
                              'الزبون:',
                              orderDetails!.customerName ?? 'غير معروف',
                              colorScheme,
                            ),
                            _buildOrderDetailRow(
                              'التاريخ:',
                              DateFormat('yyyy-MM-dd – kk:mm')
                                  .format(orderDetails!.date),
                              colorScheme,
                            ),
                            if (orderDetails!.totalPrice -
                                    (orderDetails!.paidAmount) >
                                0) ...[
                              _buildOrderDetailRow(
                                'المبلغ المدفوع:',
                                '₪${orderDetails!.paidAmount.toStringAsFixed(2)}',
                                colorScheme,
                              ),
                              _buildOrderDetailRow(
                                'المبلغ المتبقي:',
                                '₪${(orderDetails!.totalPrice - (orderDetails!.paidAmount)).toStringAsFixed(2)}',
                                colorScheme,
                                color: colorScheme.error,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildProductList(
                            orderDetails!.products ?? [], colorScheme),
                        const SizedBox(height: 16),
                        _buildDecoratedCard(
                          children: [
                            if ((orderDetails!.totalDiscount ?? 0.0) > 0)
                              _buildSummaryRow(
                                'الخصم',
                                '₪${orderDetails!.totalDiscount?.toStringAsFixed(2) ?? '0.0'}',
                                colorScheme.error,
                              ),
                            _buildSummaryRow(
                              'المجموع',
                              '₪${orderDetails!.totalPrice.toStringAsFixed(2)}',
                              colorScheme.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildTransactionsSection(
                          context,
                          orderDetails!.transactions ?? [],
                          colorScheme,
                          orderDetails!.totalPrice -
                              (orderDetails!.paidAmount),
                          widget.orderId.toString(),
                        ),
                      ],
                    ),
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

  Widget _buildProductList(
      List<OrderProduct> products, ColorScheme colorScheme) {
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
                  '${product.quantity} × ₪${product.price.toStringAsFixed(2)}',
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
                    DateFormat('dd-M-yyyy').format(transaction.date),
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontSize: 16,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₪${transaction.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: colorScheme.error),
                        onPressed: () =>
                            _showDeleteTransactionConfirmationDialog(
                                context, transaction.id, orderId),
                      ),
                    ],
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

  Future<void> addTransactionToApi(
    String orderId,
    double amount,
    DateTime date,
  ) async {
    try {
      final response = await ApiService().postRequest(
        '/api/orders/$orderId/transactions',
        {
          'amount': amount,
          'date': date.toIso8601String(),
        },
      );
      if (response.statusCode == 200) {
        fetchOrderDetailsFromApi(orderId);
      } else {
        Get.snackbar('Error', 'Failed to add transaction');
      }
    } catch (e) {
      Get.snackbar('Error', 'An error occurred while adding transaction: $e');
    }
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
                    isNumber: true,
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
                        DateFormat('yyyy-MM-dd').tryParse(dateController.text);

                    if (amount != null && date != null) {
                      if (amount > 0 &&
                          amount <=
                              (orderDetails!.totalPrice -
                                  (orderDetails!.paidAmount))) {
                        await addTransactionToApi(orderId, amount, date);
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

  Future<void> deleteTransactionFromApi(
      dynamic transactionId, dynamic orderId) async {
    try {
      final response = await ApiService()
          .deleteRequest('/api/orders/$orderId/transactions/$transactionId');
      if (response.statusCode == 200) {
        Get.snackbar('نجاح', 'تم حذف المعاملة بنجاح');
        fetchOrderDetailsFromApi(orderId);
      } else {
        Get.snackbar('خطأ', 'فشل في حذف المعاملة');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء حذف المعاملة: $e');
    }
  }

  void _showDeleteTransactionConfirmationDialog(
      BuildContext context, dynamic transactionId, String orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text('هل أنت متأكد أنك تريد حذف هذه المعاملة؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await deleteTransactionFromApi(transactionId, orderId);
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }
}
