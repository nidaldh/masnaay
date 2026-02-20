import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/services/payment_method_service.dart';

import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/payment/payment_components.dart';

import 'package:mahaly/widgets/payment/payment_method_chips_selector.dart';
import 'package:mahaly/widgets/sales/check_form.dart';

/// Main widget for managing multiple payment methods in a transaction
class MultiPaymentMethodWidget extends StatefulWidget {
  final BasePaymentProvider provider;
  final bool showSelector;

  const MultiPaymentMethodWidget({
    super.key,
    required this.provider,
    this.showSelector = true,
  });

  @override
  State<MultiPaymentMethodWidget> createState() =>
      _MultiPaymentMethodWidgetState();
}

class _MultiPaymentMethodWidgetState extends State<MultiPaymentMethodWidget> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    // Get methods that are already added
    final addedMethodIds = widget.provider.paymentMethodAmounts.keys.toSet();
    final availableToAdd = widget.provider.availablePaymentMethods
        .where((m) => m.isActive && !addedMethodIds.contains(m.id))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Sizes.paddingAll_15,
      children: [
        // Add payment method section
        if (widget.showSelector) ...[
          if (availableToAdd.isNotEmpty) ...[
            PaymentMethodChipsSelector(provider: widget.provider),
            SizedBox(height: Sizes.height_12),
          ] else if (widget.provider.paymentMethodAmounts.isEmpty) ...[
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.onSurface,
                  ),
                  SizedBox(width: Sizes.width_8),
                  Expanded(
                    child: Text(
                      'noPaymentMethods'.tr(),
                      style: textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
        // List of added payment methods
        if (widget.provider.paymentMethodAmounts.isNotEmpty) ...[
          ...widget.provider.paymentMethodAmounts.entries.map((entry) {
            final methodId = entry.key;
            final amount = entry.value;
            final method = widget.provider.availablePaymentMethods
                .firstWhere((m) => m.id == methodId);

            // Check if this is the "Checks" method
            final checksMethod = PaymentMethodService.getChecksMethod(
                widget.provider.availablePaymentMethods);
            final isCheckMethod = checksMethod != null &&
                checksMethod.id == methodId &&
                (UserManager.store?.enableChecks ?? false);

            if (isCheckMethod) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title for Checks Section to match other inputs style
                  Padding(
                    padding: EdgeInsets.only(bottom: Sizes.paddingAll_8),
                    child: Text(
                      method.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),

                  // Available Checks (if Pay)
                  if (widget.provider.paymentDirection == PaymentDirection.pay)
                    buildEnhancedChecksSection(
                        Theme.of(context), widget.provider),

                  // Check Form (Add New/List Added)
                  CheckForm(
                    paymentProvider: widget.provider,
                    useCard: false,
                  ),
                ],
              );
            }

            return PaymentMethodAmountInput(
              provider: widget.provider,
              method: method,
              currentAmount: amount,
              currentReference:
                  widget.provider.paymentMethodReferences[methodId],
              onRemove: widget.provider.availablePaymentMethods.length > 1
                  ? () {
                      widget.provider.removePaymentMethod(methodId);
                    }
                  : null,
            );
          }),
        ],
      ],
    );
  }
}
