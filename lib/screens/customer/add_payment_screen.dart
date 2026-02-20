import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/providers/payment_provider.dart';
import 'package:mahaly/screens/abstract/base_payment_screen.dart';
import 'package:mahaly/utils/snack_bar.dart';

class AddPaymentScreen extends StatelessWidget {
  final CustomerModel customer;

  const AddPaymentScreen({
    super.key,
    required this.customer,
  });

  void _onSubmit(PaymentProvider paymentProvider) async {
    if (paymentProvider.selectedPaymentMethods.isEmpty) {
      errorSnackBar('الرجاء اختيار طريقة دفع واحدة على الأقل');
      return;
    }

    bool success = await paymentProvider.addPayment();
    if (success) {
      router.pop();
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = PaymentProvider(
      customer: customer,
      unpaidAmount: customer.debt,
    );
    return BasePaymentScreen(
      paymentProvider: provider,
      title: 'إضافة معلومات الدفع',
      onSubmit: () => _onSubmit(provider),
      isPayable: false,
    );
  }
}
