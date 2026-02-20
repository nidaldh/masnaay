import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/providers/payment/contact_payment_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/payment/payment_ui_components.dart';

/// Builds the payment summary section with transaction details
Widget buildPaymentSummary(ThemeData theme, BasePaymentProvider provider,
    {bool useIcons = true}) {
  if (provider is ContactPaymentProvider && provider.selectedContact == null) {
    return buildEmptyStateWidget(
      icon: Icons.info,
      message: 'pleaseSelectCustomerFirst'.tr(),
      theme: theme,
    );
  }

  return Padding(
    padding: EdgeInsets.all(Sizes.paddingAll_16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'transactionSummary'.tr(),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.primaryColorDark,
            fontSize: Sizes.textSize_18,
          ),
        ),
        Divider(
          color: Colors.grey[300],
          thickness: Sizes.size_1,
        ),
        if (provider.selectedContact != null &&
            provider is ContactPaymentProvider)
          _buildSummaryRow(
            theme,
            label: provider.selectedContact!.hasDebit
                ? 'balanceForUs'.tr()
                : 'balanceForHim'.tr(),
            value: provider.selectedContact!.balance.abs(),
            valueColor: provider.selectedContact!.hasCredit
                ? Colors.red
                : provider.selectedContact!.hasDebit
                    ? Colors.green
                    : null,
          )
        else
          _buildSummaryRow(
            theme,
            label: 'requiredAmount'.tr(),
            value: provider.newBalance,
            valueColor: Colors.red,
          ),
        _buildSummaryRow(
          theme,
          label: 'paymentValue'.tr(),
          value: provider.paymentTotal,
        ),
        if (provider.paymentTotal > 0) ...[
          Divider(
            color: Colors.grey[300],
            thickness: Sizes.size_1,
          ),
          if (provider.selectedContact != null &&
              provider is ContactPaymentProvider)
            _buildSummaryRow(
              theme,
              label: provider.newBalance < 0
                  ? 'newBalanceForHim'.tr()
                  : 'newBalanceForUs'.tr(),
              value: provider.newBalance.abs(),
              isHighlighted: true,
            )
          else
            _buildSummaryRow(
              theme,
              label: 'remainingAmount'.tr(),
              value: provider.newBalance,
              isHighlighted: true,
            ),
        ],
      ],
    ),
  );
}

/// Helper widget to build a row containing a label-value pair.
Widget _buildSummaryRow(
  ThemeData theme, {
  required String label,
  required num? value,
  bool isHighlighted = false,
  Color? valueColor,
}) {
  if (value == null || value == 0) return const SizedBox.shrink();
  String displayValue = numberFormatter.format(value);

  Color textColor = theme.primaryColorDark;
  if (valueColor != null) {
    textColor = valueColor;
  } else if (isHighlighted) {
    textColor = theme.colorScheme.primary;
  }

  return Padding(
    padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
            color: isHighlighted
                ? theme.colorScheme.primary
                : theme.primaryColorDark,
          ),
        ),
        Text(
          displayValue,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    ),
  );
}
