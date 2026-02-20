import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/providers/payment/contact_payment_provider.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/screens/abstract/base_payment_screen.dart';
import 'package:mahaly/screens/common/access_denied_screen.dart';
import 'package:provider/provider.dart';

class AddPaymentScreen extends StatefulWidget {
  const AddPaymentScreen({super.key});

  @override
  State<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends State<AddPaymentScreen> {
  late ContactPaymentProvider _paymentProvider;

  @override
  void initState() {
    super.initState();
    final permissionProvider = context.read<PermissionProvider>();
    PaymentDirection paymentDirection = PaymentDirection.receive;

    if (permissionProvider
        .hasPermission(AppPermissions.actionPaymentPayCreate)) {
      paymentDirection = PaymentDirection.pay;
    } else if (permissionProvider
        .hasPermission(AppPermissions.actionPaymentReceiveCreate)) {
      paymentDirection = PaymentDirection.receive;
    }

    _paymentProvider = ContactPaymentProvider(
      contact: null,
      paymentDirection: paymentDirection,
    );
  }

  @override
  void dispose() {
    _paymentProvider.dispose();
    super.dispose();
  }

  void _onSubmit() async {
    await _paymentProvider.addPayment(context: context);
  }

  @override
  Widget build(BuildContext context) {
    final PermissionProvider permissionProvider =
        context.read<PermissionProvider>();

    if (!permissionProvider
            .hasPermission(AppPermissions.actionPaymentPayCreate) &&
        !permissionProvider
            .hasPermission(AppPermissions.actionPaymentReceiveCreate)) {
      return AccessDeniedScreen();
    }

    return BasePaymentScreen(
      paymentProvider: _paymentProvider,
      title: 'addPayment'.tr(),
      onSubmit: _onSubmit,
      showPaymentDirectionToggle: true,
      enableContactSelection: true,
    );
  }
}
