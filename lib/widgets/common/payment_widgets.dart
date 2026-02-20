import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class PaymentMethodOption {
  final PaymentEnum type;
  final IconData icon;
  final String label;
  final bool enabled;

  const PaymentMethodOption({
    required this.type,
    required this.icon,
    required this.label,
    this.enabled = true,
  });
}

List<PaymentMethodOption> getDefaultPaymentMethods() {
  return [
    PaymentMethodOption(
      type: PaymentEnum.cash,
      icon: Icons.money,
      label: 'cash'.tr(),
      enabled: true,
    ),
    if (UserManager.store?.enableChecks ?? false)
      PaymentMethodOption(
        type: PaymentEnum.checks,
        icon: Icons.check,
        label: 'checks'.tr(),
        enabled: UserManager.store?.enableChecks ?? false,
      ),
  ];
}

Widget buildCashSection(
  ThemeData theme,
  BasePaymentProvider paymentProvider,
) {
  return Row(
    children: [
      Text(
        'cashAmount'.tr(),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.primaryColorDark,
        ),
      ),
      SizedBox(width: Sizes.paddingAll_8),
      Expanded(
        child: CustomizedInputField(
          controller: paymentProvider.cashAmountController,
          key: const Key('cashAmountInput'),
          labelText: 'enterCashAmount'.tr(),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) {
            paymentProvider.updateCashAmount(value);
          },
        ),
      ),
    ],
  );
}
