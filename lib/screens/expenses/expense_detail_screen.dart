import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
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
        errorSnackBar('خطأ' 'فشل في حذف المصروف');
      }
    } catch (e) {
      errorSnackBar('خطأ$e');
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text('هل أنت متأكد أنك تريد حذف هذا المصروف؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                deleteExpense();
              },
              child: const Text('حذف'),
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
        errorSnackBar('خطأ' 'فشل في تحميل تفاصيل المصروف');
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
        padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_10),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : expenseDetails == null
                ? Center(
                    child: Text(
                      'لم يتم العثور على تفاصيل المصروف.',
                      style: TextStyle(
                        fontSize: Sizes.textSize_18,
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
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
                            ),
                            _buildDetailRow(
                              'الفئة:',
                              expenseDetails!.category,
                            ),
                            _buildDetailRow(
                              'التاريخ:',
                              dateFormatter
                                  .format(DateTime.parse(expenseDetails!.date)),
                            ),
                            _buildDetailRow(
                              'المجموع:',
                              numberFormatter.format(expenseDetails!.total),
                            ),
                            if (expenseDetails!.total >
                                expenseDetails!.paidAmount)
                              _buildDetailRow(
                                'المبلغ المتبقي:',
                                numberFormatter.format(expenseDetails!.total -
                                    expenseDetails!.paidAmount),
                                red: true,
                              ),
                          ],
                        ),
                        SizedBox(height: Sizes.paddingAll_16),
                        PaymentsListWidget(
                          payments: expenseDetails?.payments ?? [],
                          deletePayment: deletePayment,
                        ),
                        if (expenseDetails!.total > expenseDetails!.paidAmount)
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: Sizes.paddingAll_16),
                            child: Center(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final added = await router.push(
                                    '/expense-payment',
                                    extra: {
                                      'expense': expenseDetails,
                                    },
                                  );
                                  if (added == true) {
                                    fetchExpenseDetailsFromApi(
                                        widget.expenseId);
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

  deletePayment(PaymentModel payment) async {
    try {
      final response = await ApiService().deleteRequest(
        '/api/v1/expenses/${widget.expenseId}/payment/${payment.id}',
        data: {'type': payment.type},
      );
      if (response.statusCode == 200) {
        fetchExpenseDetailsFromApi(widget.expenseId);
      }
    } catch (e, s) {
      ApiService().logError(e, s);
    }
  }

  Widget _buildDetailRow(String label, String value, {bool red = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: Sizes.textSize_16,
              color: red ? Colors.red : null,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: Sizes.textSize_16,
              fontWeight: FontWeight.bold,
              color: red ? Colors.red : null,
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
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        spacing: Sizes.paddingAll_5,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
