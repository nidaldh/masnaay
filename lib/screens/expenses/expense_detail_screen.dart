import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/expenses/components/expense_detail_components.dart';
import 'package:mahaly/screens/expenses/desktop_expense_detail_layout.dart';
import 'package:mahaly/screens/expenses/mobile_expense_detail_layout.dart';
import 'package:mahaly/screens/responsive_layout.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';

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
      final response =
          await ApiClient.delete('/api/v1/expenses/${widget.expenseId}');
      if (response.statusCode == 200) {
        GoRouter.of(context).pop();
      } else {
        errorSnackBar(context, 'خطأ' 'فشل في حذف المصروف');
      }
    } catch (e) {
      errorSnackBar(context, 'خطأ$e');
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
      final response = await ApiClient.get('/api/v1/expenses/$expenseId');
      if (response.statusCode == 200) {
        setState(() {
          expenseDetails = ExpenseModel.fromJson(response.data);
        });
      } else {
        setState(() {
          expenseDetails = null;
        });
        errorSnackBar(context, 'خطأ' 'فشل في تحميل تفاصيل المصروف');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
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
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (expenseDetails == null) {
      return const ExpenseNotFoundMessage();
    }

    return ResponsiveLayout(
      mobileBody: MobileExpenseDetailLayout(
        expenseDetails: expenseDetails!,
        deletePayment: deletePayment,
      ),
      desktopBody: DesktopExpenseDetailLayout(
        expenseDetails: expenseDetails!,
        deletePayment: deletePayment,
      ),
    );
  }

  Future<void> deletePayment(PaymentModel payment) async {
    try {
      final response = await ApiClient.delete(
        '/api/v1/expenses/${widget.expenseId}/payment/${payment.id}',
        data: {'type': payment.type.code},
      );
      if (response.statusCode == 200) {
        fetchExpenseDetailsFromApi(widget.expenseId);
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    }
  }
}
