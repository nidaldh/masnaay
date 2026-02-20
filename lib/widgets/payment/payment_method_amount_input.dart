import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

/// Widget for inputting amount and optional reference for a payment method
class PaymentMethodAmountInput extends StatelessWidget {
  final BasePaymentProvider provider;
  final PaymentMethodModel method;
  final num currentAmount;
  final String? currentReference;
  final VoidCallback? onRemove;

  const PaymentMethodAmountInput({
    super.key,
    required this.provider,
    required this.method,
    required this.currentAmount,
    this.currentReference,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: Sizes.height_10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with method name and remove button
            Row(
              children: [
                Icon(
                  _getIconForMethod(method),
                  color: theme.colorScheme.primary,
                  size: Sizes.iconSize_20,
                ),
                SizedBox(width: Sizes.width_8),
                Expanded(
                  child: Text(
                    method.name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    icon: Icon(Icons.close, size: Sizes.iconSize_20),
                    color: theme.colorScheme.error,
                    onPressed: onRemove,
                    tooltip: 'removePaymentMethod'.tr(),
                  ),
              ],
            ),
            SizedBox(height: Sizes.height_12),

            // Amount input
            CustomizedInputField(
              key: Key('amount_${method.id}'),
              labelText: 'amountLabel'.tr(),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              value: currentAmount > 0 ? currentAmount.toString() : '',
              readOnly: method.isChecks(),
              onChanged: (value) {
                if (method.isChecks()) {
                  return; // Prevent manual edits for checks
                }
                final amount = num.tryParse(value) ?? 0;
                provider.setPaymentMethodAmount(method.id, amount);
              },
              decoration: InputDecoration(
                prefixIcon:
                    Icon(Icons.attach_money, color: theme.colorScheme.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
                fillColor:
                    method.isChecks() ? Colors.grey[100] : theme.cardColor,
                filled: true,
              ),
            ),

            // Reference input (conditional)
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
                  prefixIcon:
                      Icon(Icons.receipt, color: theme.colorScheme.primary),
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
