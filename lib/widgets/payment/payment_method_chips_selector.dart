import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/payment/payment_method_chip.dart';

class PaymentMethodChipsSelector extends StatelessWidget {
  final BasePaymentProvider provider;

  const PaymentMethodChipsSelector({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'selectPaymentMethod'.tr(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        SizedBox(height: Sizes.height_16),
        Wrap(
          spacing: Sizes.width_10,
          runSpacing: Sizes.height_10,
          children: provider.availablePaymentMethods
              .where((m) => m.isActive)
              .map((method) {
            final isSelected =
                provider.paymentMethodAmounts.containsKey(method.id);
            return PaymentMethodChip(
              method: method,
              isSelected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  provider.selectPaymentMethod(method.id);
                  // Auto-fill required amount if it's the first method added
                  if (provider.paymentMethodAmounts.isEmpty &&
                      provider.requiredAmount > 0) {
                    provider.setPaymentMethodAmount(
                        method.id, provider.requiredAmount);
                  } else {
                    provider.setPaymentMethodAmount(method.id, 0);
                  }
                } else {
                  provider.removePaymentMethod(method.id);
                }
              },
            );
          }).toList(),
        ),
        if (provider.availablePaymentMethods.isEmpty &&
            !provider.isLoadingPaymentMethods)
          Padding(
            padding: EdgeInsets.only(top: Sizes.height_8),
            child: Text(
              'noPaymentMethods'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ),
      ],
    );
  }
}
