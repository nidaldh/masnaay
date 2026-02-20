import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';

import 'package:mahaly/providers/contact_payment_provider.dart';
import 'package:mahaly/screens/abstract/base_payment_screen.dart';
import 'package:mahaly/const/router.dart';

class AddPaymentScreen extends StatelessWidget {
  final ContactModel contact;

  const AddPaymentScreen({
    super.key,
    required this.contact,
  });

  void onSubmit(ContactPaymentProvider paymentProvider) async {
    bool success = await paymentProvider.addPayment();
    if (success) {
      router.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = ContactPaymentProvider(
      contact: contact,
      paymentDirection: contact.type == ContactType.vendor
          ? PaymentDirection.pay
          : PaymentDirection.receive,
    ); // Instantiate the provider
    return BasePaymentScreen(
      paymentProvider: paymentProvider,
      title: 'إضافة دفعة ',
      onSubmit: () => onSubmit(paymentProvider),
      showPaymentDirectionToggle: true,
    );
  }
}
