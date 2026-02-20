import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/providers/payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';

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

Widget buildPaymentMethodSelector(
  ThemeData theme,
  PaymentProvider paymentProvider,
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
                          paymentProvider.addPaymentMethod(method.type);
                        } else {
                          paymentProvider.removePaymentMethod(method.type);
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
  dynamic paymentProvider,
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
            child: TextField(
              controller: paymentProvider.cashAmountController,
              decoration: InputDecoration(
                labelText: 'أدخل المبلغ النقدي',
                prefixIcon: const Icon(Icons.money),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                ),
              ),
              keyboardType: TextInputType.number,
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
