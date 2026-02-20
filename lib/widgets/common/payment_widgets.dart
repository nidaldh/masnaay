import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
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
      label: 'نقداً',
      enabled: true,
    ),
    if (UserManager.store?.enableChecks ?? false)
      PaymentMethodOption(
        type: PaymentEnum.checks,
        icon: Icons.check,
        label: 'شيكات',
        enabled: UserManager.store?.enableChecks ?? false,
      ),
  ];
}

Widget buildPaymentMethodSelector(
  ThemeData theme,
  BasePaymentProvider paymentProvider,
  Function setState,
) {
  if (paymentProvider.paymentMethods.length == 1 &&
      paymentProvider.selectedPaymentMethods.isNotEmpty) {
    return SizedBox();
  }

  return Card(
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10)),
    margin: EdgeInsets.zero,
    child: Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'وسائل الدفع',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.primaryColorDark,
            ),
          ),
          SizedBox(height: Sizes.paddingAll_8),
          Wrap(
            spacing: Sizes.paddingAll_12,
            runSpacing: Sizes.paddingAll_8,
            children: paymentProvider.paymentMethods
                .where((method) => method.enabled)
                .map((method) => ChoiceChip(
                      avatar: Icon(method.icon),
                      label: Text(method.label),
                      labelStyle: TextStyle(
                        color: paymentProvider.selectedPaymentMethods
                                .contains(method.type)
                            ? Colors.white
                            : theme.primaryColorDark,
                      ),
                      selectedColor: theme.primaryColor,
                      backgroundColor: Colors.white,
                      selected: paymentProvider.selectedPaymentMethods
                          .contains(method.type),
                      onSelected: (bool selected) {
                        if (selected) {
                          paymentProvider.togglePaymentMethod(method.type);
                        } else {
                          paymentProvider.togglePaymentMethod(method.type);
                        }
                        setState();
                      },
                    ))
                .toList(),
          ),
        ],
      ),
    ),
  );
}

Widget buildCashSection(
  ThemeData theme,
  BasePaymentProvider paymentProvider,
  Function setState,
) {
  return Card(
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10)),
    margin: EdgeInsets.zero,
    child: Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Row(
        children: [
          Text(
            'المبلغ النقدي',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.primaryColorDark,
            ),
          ),
          SizedBox(width: Sizes.paddingAll_8),
          Expanded(
            child: CustomizedInputField(
              controller: paymentProvider.cashAmountController,
              labelText: 'أدخل المبلغ النقدي',
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) {
                setState();
              },
            ),
          ),
        ],
      ),
    ),
  );
}
