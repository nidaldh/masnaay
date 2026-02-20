import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/screens/abstract/base_payment_screen.dart';
import 'package:mahaly/providers/payment/expense_payment_provider.dart';
import 'package:easy_localization/easy_localization.dart';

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
      title: 'addPaymentInfoTitle'.tr(),
      onSubmit: () => onSubmit(context, provider),
      showPaymentDirectionToggle: false,
    );
  }
}
