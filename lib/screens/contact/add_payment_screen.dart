import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/providers/contact_payment_provider.dart';
import 'package:mahaly/screens/abstract/base_payment_screen.dart';
import 'package:mahaly/const/router.dart';

class AddPaymentScreen extends StatelessWidget {
  const AddPaymentScreen({super.key});

  void onSubmit(ContactPaymentProvider paymentProvider) async {
    bool success = await paymentProvider.addPayment();
    if (success) {
      router.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = ContactPaymentProvider(
      contact: null,
      paymentDirection: PaymentDirection.receive,
    );

    return BasePaymentScreen(
      paymentProvider: paymentProvider,
      title: 'إضافة دفعة',
      onSubmit: () => onSubmit(paymentProvider),
      showPaymentDirectionToggle: true,
      enableContactSelection: true,
    );
  }
}
