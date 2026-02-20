import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/utils/sizes.dart';

/// Widget for selecting a payment method from available methods
class PaymentMethodSelector extends StatelessWidget {
  final List<PaymentMethodModel> availableMethods;
  final PaymentMethodModel? selectedMethod;
  final Function(PaymentMethodModel) onMethodSelected;
  final bool showSystemMethods;
  final bool showCustomMethods;

  const PaymentMethodSelector({
    super.key,
    required this.availableMethods,
    this.selectedMethod,
    required this.onMethodSelected,
    this.showSystemMethods = true,
    this.showCustomMethods = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredMethods = availableMethods.where((method) {
      if (method.isSystem && !showSystemMethods) return false;
      if (!method.isSystem && !showCustomMethods) return false;
      return method.isActive;
    }).toList();

    if (filteredMethods.isEmpty) {
      return Container(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
        child: Text(
          'noPaymentMethods'.tr(),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return DropdownButtonFormField<PaymentMethodModel>(
      isExpanded: true,
      initialValue: selectedMethod,
      decoration: InputDecoration(
        labelText: 'selectPaymentMethod'.tr(),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
        prefixIcon: Icon(Icons.payment, color: theme.colorScheme.primary),
      ),
      items: filteredMethods.map((method) {
        return DropdownMenuItem<PaymentMethodModel>(
          value: method,
          child: Row(
            children: [
              Icon(
                _getIconForMethod(method),
                size: Sizes.iconSize_20,
                color: theme.colorScheme.primary,
              ),
              SizedBox(width: Sizes.width_8),
              Expanded(
                child: Text(
                  method.name,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              if (method.isSystem)
                Container(
                  margin: EdgeInsets.only(left: Sizes.width_8),
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_6,
                    vertical: Sizes.paddingAll_2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(Sizes.radius_4),
                  ),
                  child: Text(
                    'systemPaymentMethod'.tr(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
      onChanged: (method) {
        if (method != null) {
          onMethodSelected(method);
        }
      },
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
