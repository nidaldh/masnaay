import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/sizes.dart';

/// Widget for cash payment section (legacy support)
class CashPaymentSection extends StatelessWidget {
  final BasePaymentProvider provider;
  final PaymentDirection mode;

  const CashPaymentSection({
    super.key,
    required this.provider,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.money,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'cashAmount'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CustomizedInputField(
              controller: provider.cashAmountController,
              labelText: 'enterCashAmount'.tr(),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) {
                // Update payment method amount if Cash method is available
                final cashMethod = provider.getPaymentMethodById(
                  provider.selectedPaymentMethodId ?? 0,
                );
                if (cashMethod != null && cashMethod.isCash()) {
                  final amount = num.tryParse(value) ?? 0;
                  provider.setPaymentMethodAmount(cashMethod.id, amount);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Generic payment method section widget
class PaymentMethodSection extends StatelessWidget {
  final BasePaymentProvider provider;
  final PaymentMethodModel method;
  final PaymentDirection mode;

  const PaymentMethodSection({
    super.key,
    required this.provider,
    required this.method,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentAmount = provider.paymentMethodAmounts[method.id] ?? 0;
    final currentReference = provider.paymentMethodReferences[method.id];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getIconForMethod(method),
                  color: theme.colorScheme.primary,
                  size: Sizes.iconSize_20,
                ),
                SizedBox(width: Sizes.width_8),
                Text(
                  method.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_12),
            CustomizedInputField(
              key: Key('amount_${method.id}'),
              labelText: 'amountLabel'.tr(),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              initialValue: currentAmount > 0 ? currentAmount.toString() : '',
              onChanged: (value) {
                final amount = num.tryParse(value) ?? 0;
                provider.setPaymentMethodAmount(method.id, amount);
              },
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.attach_money, color: theme.colorScheme.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
              ),
            ),
            if (method.requiresReference) ...[
              SizedBox(height: Sizes.height_12),
              CustomizedInputField(
                key: Key('reference_${method.id}'),
                labelText: 'enterReference'.tr(),
                initialValue: currentReference ?? '',
                onChanged: (value) {
                  provider.setPaymentMethodReference(
                    method.id,
                    value.isNotEmpty ? value : null,
                  );
                },
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.receipt, color: theme.colorScheme.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                  helperText: 'referenceRequired'.tr(),
                  helperMaxLines: 2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getIconForMethod(PaymentMethodModel method) {
    if (method.isCash()) {
      return Icons.money;
    } else if (method.isChecks()) {
      return Icons.check;
    } else {
      return Icons.payment;
    }
  }
}
