import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class ExpenseDetailScreen extends StatefulWidget {
  final dynamic expenseId;

  const ExpenseDetailScreen({super.key, required this.expenseId});

  @override
  State<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<ExpenseDetailScreen> {
  bool isLoading = false;
  ExpenseModel? expenseDetails;

  @override
  void initState() {
    super.initState();
    fetchExpenseDetailsFromApi(widget.expenseId);
  }

  Future<void> fetchExpenseDetailsFromApi(dynamic expenseId) async {
    setState(() {
      isLoading = true;
    });
    try {
      final response =
          await ApiService().getRequest('/api/expenses/$expenseId');
      if (response.statusCode == 200) {
        setState(() {
          expenseDetails = ExpenseModel.fromJson(response.data);
        });
      } else {
        setState(() {
          expenseDetails = null;
        });
        Get.snackbar('Error', 'Failed to fetch expense details');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      setState(() {
        expenseDetails = null;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> addTransactionToApi(
    String expenseId,
    double amount,
    DateTime date,
  ) async {
    try {
      final response = await ApiService()
          .postRequest('/api/expenses/$expenseId/transactions', {
        'amount': amount,
        'date': DateFormat('yyyy-MM-dd').format(date),
      });
      if (response.statusCode == 201) {
        fetchExpenseDetailsFromApi(expenseId);
      } else {
        Get.snackbar('Error', 'Failed to add transaction');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to add transaction');
    }
  }

  void _addTransaction(BuildContext context, String expenseId) {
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
              title: const Text('إضافة دفعة'),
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
                        setState(() {
                          dateController.text =
                              DateFormat('yyyy-MM-dd').format(pickedDate);
                        });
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
                              (expenseDetails!.total -
                                  expenseDetails!.paidAmount)) {
                        await addTransactionToApi(expenseId, amount, date);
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

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return BaseScreen(
      title: 'تفاصيل المصروف',
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : expenseDetails == null
                ? Center(
                    child: Text(
                      'لم يتم العثور على تفاصيل المصروف.',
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
                            _buildDetailRow(
                              'الاسم:',
                              expenseDetails!.name,
                              colorScheme,
                            ),
                            _buildDetailRow(
                              'الفئة:',
                              expenseDetails!.category,
                              colorScheme,
                            ),
                            _buildDetailRow(
                              'التاريخ:',
                              DateFormat('yyyy-MM-dd')
                                  .format(DateTime.parse(expenseDetails!.date)),
                              colorScheme,
                            ),
                            _buildDetailRow(
                              'المجموع:',
                              '₪${expenseDetails!.total}',
                              colorScheme,
                            ),
                            if (expenseDetails!.total >
                                expenseDetails!.paidAmount)
                              _buildDetailRow(
                                'المبلغ المتبقي:',
                                '₪${expenseDetails!.total - expenseDetails!.paidAmount}',
                                colorScheme,
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildTransactionList(
                            expenseDetails!.transactions, colorScheme),
                        if (expenseDetails!.total > expenseDetails!.paidAmount)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(
                              child: ElevatedButton(
                                onPressed: () => _addTransaction(
                                    context, widget.expenseId.toString()),
                                child: const Text('إضافة دفعة'),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, ColorScheme colorScheme) {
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
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(
      List<ExpenseTransaction> transactions, ColorScheme colorScheme) {
    return _buildDecoratedCard(
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'الدفعات',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        ...transactions.map((transaction) {
          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                title: Text(
                  DateFormat('dd-M-yyyy')
                      .format(DateTime.parse(transaction.date)),
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 16,
                  ),
                ),
                trailing: Text(
                  '₪${transaction.amount}',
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
}
