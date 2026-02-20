import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/screens/abstract/base_payment_screen.dart';
import 'package:mahaly/providers/expense_payment_provider.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ExpensePaymentScreen extends StatelessWidget {
  final ExpenseModel expense;

  const ExpensePaymentScreen({super.key, required this.expense});

  void onSubmit(
      BuildContext context, ExpensePaymentProvider paymentProvider) async {
    bool success = await paymentProvider.addPayment(context: context);
    if (success) {
      GoRouter.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = ExpensePaymentProvider(expense: expense);
    return BasePaymentScreen(
      paymentProvider: provider,
      title: 'إضافة معلومات الدفع',
      onSubmit: () => onSubmit(context, provider),
      showPaymentDirectionToggle: false,
    );
  }
}
