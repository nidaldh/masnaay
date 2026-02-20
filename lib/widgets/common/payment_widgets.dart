import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';

Widget buildPaymentMethodSelector(
    ThemeData theme, dynamic paymentProvider, Function setState) {
  return Card(
    color: theme.cardColor.withValues(alpha: 0.8),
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
            children: [
              ChoiceChip(
                avatar: Icon(Icons.money),
                label: const Text('نقداً'),
                labelStyle: TextStyle(
                  color: paymentProvider.selectedPaymentMethods
                          .contains(PaymentEnum.cash)
                      ? Colors.white
                      : theme.primaryColorDark,
                ),
                selectedColor: theme.primaryColor,
                backgroundColor: Colors.white,
                selected: paymentProvider.selectedPaymentMethods
                    .contains(PaymentEnum.cash),
                onSelected: (bool selected) {
                    if (selected) {
                      paymentProvider.addPaymentMethod(PaymentEnum.cash);
                    } else {
                      paymentProvider.removePaymentMethod(PaymentEnum.cash);
                    }
                    setState();
                },
              ),
              ChoiceChip(
                avatar: Icon(Icons.check),
                label: const Text('شيكات'),
                labelStyle: TextStyle(
                  color: paymentProvider.selectedPaymentMethods
                          .contains(PaymentEnum.checks)
                      ? Colors.white
                      : theme.primaryColorDark,
                ),
                selectedColor: theme.primaryColor,
                backgroundColor: Colors.white,
                selected: paymentProvider.selectedPaymentMethods
                    .contains(PaymentEnum.checks),
                onSelected: (bool selected) {
                    if (selected) {
                      paymentProvider.addPaymentMethod(PaymentEnum.checks);
                    } else {
                      paymentProvider.removePaymentMethod(PaymentEnum.checks);
                    }
                    setState();
                },
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget buildCashSection(
    ThemeData theme, dynamic paymentProvider, Function setState) {
  return Card(
    color: theme.cardColor.withValues(alpha: 0.8),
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
