import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';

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

  Future<void> deleteExpense() async {
    try {
      final response = await ApiService()
          .deleteRequest('/api/v1/expenses/${widget.expenseId}');
      if (response.statusCode == 200) {
        router.pop();
      } else {
        errorSnackBar('Error' + 'Failed to delete expense');
      }
    } catch (e) {
      errorSnackBar('Error' + e.toString());
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text('Are you sure you want to delete this expense?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                deleteExpense();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> fetchExpenseDetailsFromApi(dynamic expenseId) async {
    setState(() {
      isLoading = true;
    });
    try {
      final response =
          await ApiService().getRequest('/api/v1/expenses/$expenseId');
      if (response.statusCode == 200) {
        setState(() {
          expenseDetails = ExpenseModel.fromJson(response.data);
        });
      } else {
        setState(() {
          expenseDetails = null;
        });
        errorSnackBar('Error' + 'Failed to load expense details');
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
          .postRequest('/api/v1/expenses/$expenseId/transactions', {
        'amount': amount,
        'date': dateFormatter.format(date),
      });
      if (response.statusCode == 201) {
        fetchExpenseDetailsFromApi(expenseId);
      }
    } catch (e) {
      errorSnackBar('Error' + e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return BaseScreen(
      title: 'تفاصيل المصروف',
      actions: [
        IconButton(
          icon: const Icon(Icons.delete),
          onPressed: _confirmDelete,
        ),
      ],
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
                              dateFormatter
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
                        PaymentsListWidget(
                            payments: expenseDetails?.payments ?? []),
                        if (expenseDetails!.total > expenseDetails!.paidAmount)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final added = await router.push(
                                    '/expense-payment',
                                    extra: {
                                      'expense': expenseDetails,
                                    },
                                  );
                                  if(added == true){
                                    fetchExpenseDetailsFromApi(widget.expenseId);
                                  }
                                },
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
