import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/providers/payment/contact_payment_provider.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/screens/abstract/base_payment_screen.dart';
import 'package:mahaly/screens/common/access_denied_screen.dart';
import 'package:provider/provider.dart';

class AddPaymentScreen extends StatelessWidget {
  const AddPaymentScreen({super.key});

  void onSubmit(
      BuildContext context, ContactPaymentProvider paymentProvider) async {
    await paymentProvider.addPayment(context: context);
  }

  @override
  Widget build(BuildContext context) {
    final PermissionProvider permissionProvider =
        context.read<PermissionProvider>();
    late PaymentDirection paymentDirection;
    if (permissionProvider
        .hasPermission(AppPermissions.actionPaymentPayCreate)) {
      paymentDirection = PaymentDirection.pay;
    } else if (permissionProvider
        .hasPermission(AppPermissions.actionPaymentReceiveCreate)) {
      paymentDirection = PaymentDirection.receive;
    } else {
      return AccessDeniedScreen();
    }

    final paymentProvider = ContactPaymentProvider(
      contact: null,
      paymentDirection: paymentDirection,
    );

    return BasePaymentScreen(
      paymentProvider: paymentProvider,
      title: 'addPayment'.tr(),
      onSubmit: () => onSubmit(context, paymentProvider),
      showPaymentDirectionToggle: true,
      enableContactSelection: true,
    );
  }
}
