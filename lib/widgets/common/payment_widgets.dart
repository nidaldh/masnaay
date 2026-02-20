import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class PaymentMethodOption {
  final PaymentEnum? type; // For Cash/Checks
  final PaymentMethodModel? method; // For custom methods
  final IconData icon;
  final String label;
  final bool enabled;

  const PaymentMethodOption({
    this.type,
    this.method,
    required this.icon,
    required this.label,
    this.enabled = true,
  }) : assert(
          type != null || method != null,
          'Either type or method must be provided',
        );

  /// Factory constructor for Cash payment method
  factory PaymentMethodOption.cash() {
    return PaymentMethodOption(
      type: PaymentEnum.cash,
      icon: Icons.money,
      label: 'cash'.tr(),
      enabled: true,
    );
  }

  /// Factory constructor for Checks payment method
  factory PaymentMethodOption.checks({bool enabled = true}) {
    return PaymentMethodOption(
      type: PaymentEnum.checks,
      icon: Icons.check,
      label: 'checks'.tr(),
      enabled: enabled,
    );
  }

  /// Factory constructor for custom payment method
  factory PaymentMethodOption.fromPaymentMethod(PaymentMethodModel method) {
    IconData icon;
    if (method.isCash()) {
      icon = Icons.money;
    } else if (method.isChecks()) {
      icon = Icons.check;
    } else {
      icon = Icons.payment; // Default for custom methods
    }

    return PaymentMethodOption(
      method: method,
      icon: icon,
      label: method.name,
      enabled: method.isActive,
    );
  }

  /// Get the payment method ID if available
  int? get paymentMethodId {
    return method?.id;
  }

  /// Check if this is a custom payment method
  bool get isCustom => method != null && type == null;
}

/// Get default payment methods (fallback when API methods are not available)
/// This is deprecated in favor of dynamic payment methods from API
List<PaymentMethodOption> getDefaultPaymentMethods() {
  return [
    PaymentMethodOption.cash(),
    if (UserManager.store?.enableChecks ?? false)
      PaymentMethodOption.checks(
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
