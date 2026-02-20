import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/screens/abstract/base_payment_screen.dart';
import 'package:mahaly/providers/expense_payment_provider.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ExpensePaymentScreen extends StatelessWidget {
  final ExpenseModel expense;

  const ExpensePaymentScreen({super.key, required this.expense});

  void onSubmit(ExpensePaymentProvider paymentProvider) async {
    if (paymentProvider.selectedPaymentMethods.isEmpty) {
      errorSnackBar('الرجاء اختيار طريقة دفع واحدة على الأقل');
      return;
    }

    bool success = await paymentProvider.addPayment();
    if (success) {
      router.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = ExpensePaymentProvider(
      expense: expense,
    )..fetchAvailableChecks();
    return BasePaymentScreen(
      paymentProvider: provider,
      title: 'إضافة معلومات الدفع',
      onSubmit: () => onSubmit(provider),
      showPaymentDirectionToggle: false,
    );
  }
}
