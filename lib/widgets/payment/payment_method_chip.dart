import 'package:flutter/material.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/utils/sizes.dart';

class PaymentMethodChip extends StatelessWidget {
  final PaymentMethodModel method;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const PaymentMethodChip({
    super.key,
    required this.method,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ChoiceChip(
      label: Text(method.name),
      selected: isSelected,
      onSelected: onSelected,
      avatar: Icon(
        _getIconForMethod(method),
        size: Sizes.iconSize_18,
        color: isSelected
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.primary,
      ),
      selectedColor: theme.colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_8,
        vertical: Sizes.paddingAll_4,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_20),
        side: BorderSide(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.outline,
          width: 1,
        ),
      ),
    );
  }

  IconData _getIconForMethod(PaymentMethodModel method) {
    if (method.isCash()) {
      return Icons.money;
    } else if (method.isChecks()) {
      return Icons.check_circle_outline;
    } else {
      return Icons.payment;
    }
  }
}
