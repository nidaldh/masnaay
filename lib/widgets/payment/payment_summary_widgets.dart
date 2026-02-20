import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/providers/contact_payment_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/payment/payment_ui_components.dart';

/// Builds the payment summary section with transaction details
Widget buildPaymentSummary(ThemeData theme, BasePaymentProvider provider,
    {bool useIcons = true}) {
  if (provider.selectedContact == null && provider.unpaidAmount == 0) {
    return buildEmptyStateWidget(
      icon: Icons.info,
      message: 'pleaseSelectCustomerFirst'.tr(),
      theme: theme,
    );
  }
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionHeader(
        title: 'transactionSummary'.tr(),
        icon: Icons.summarize,
        theme: theme,
      ),
      const Divider(),
      if (provider.selectedContact != null &&
          provider is ContactPaymentProvider)
        buildSummaryRow(
          provider.selectedContact!.hasDebit ? 'debt'.tr() : 'balance'.tr(),
          provider.selectedContact!.balance.abs(),
          theme,
          valueColor: provider.selectedContact!.hasCredit
              ? Colors.red
              : provider.selectedContact!.hasDebit
                  ? Colors.green
                  : null,
        )
      else
        buildSummaryRow(
          'requiredAmount'.tr(),
          provider.requiredAmount,
          theme,
          valueColor: Colors.red,
        ),
      buildSummaryRow(
        'paymentValue'.tr(),
        provider.paymentTotal,
        theme,
      ),
      if (provider.selectedContact != null &&
          provider is! ContactPaymentProvider &&
          provider.selectedContact!.hasCredit)
        buildSummaryRow(
          'usedCredit'.tr(),
          provider.contactCredit,
          theme,
          isRemaining: true,
        ),
      if (provider.paymentTotal > 0) ...[
        if (provider.selectedContact != null &&
            provider is ContactPaymentProvider)
          buildSummaryRow(
            'newBalance'.tr(),
            provider.remainingAmount,
            theme,
            isRemaining: true,
          )
        else
          buildSummaryRow(
            'remaining'.tr(),
            provider.remainingAmount,
            theme,
            isRemaining: true,
          ),
      ],
    ],
  );
}

/// Builds a summary row with label, amount, and optional icon
Widget buildSummaryRow(String label, num amount, ThemeData theme,
    {bool isTotal = false,
    bool isRemaining = false,
    IconData? icon,
    Color? valueColor}) {
  Color textColor = theme.primaryColor;
  if (valueColor == null) {
    if (isTotal) {
      textColor = theme.colorScheme.error;
    } else if (isRemaining) {
      textColor = amount <= 0 ? Colors.green : theme.primaryColor;
    }
  } else {
    textColor = valueColor;
  }

  return Padding(
    padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: theme.primaryColorDark.withAlpha(70)),
              SizedBox(width: 8),
            ],
            Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.primaryColorDark,
              ),
            ),
          ],
        ),
        Text(
          numberFormatter.format(amount),
          style: theme.textTheme.titleMedium?.copyWith(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

/// Builds payment method summary with cash and checks breakdown
Widget buildPaymentMethodSummary(
    ThemeData theme, BasePaymentProvider provider) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (provider.getCashAmount > 0) ...[
        buildMethodRow(
          'cashAmount'.tr(),
          provider.getCashAmount,
          theme,
          icon: Icons.money,
        ),
        SizedBox(height: Sizes.paddingAll_8),
      ],
      if (provider.getChecksTotal > 0) ...[
        buildMethodRow(
          'checksTotal'.tr(),
          provider.getChecksTotal,
          theme,
          icon: Icons.check_circle,
        ),
        SizedBox(height: Sizes.paddingAll_8),
      ],
      const Divider(),
      buildMethodRow(
        'totalPaymentAmount'.tr(),
        provider.paymentTotal,
        theme,
        isTotal: true,
        icon: Icons.calculate,
      ),
    ],
  );
}

/// Helper widget for payment method summary rows
Widget buildMethodRow(String label, num amount, ThemeData theme,
    {bool isTotal = false, IconData? icon}) {
  return Row(
    children: [
      if (icon != null) ...[
        Icon(icon, size: 18, color: theme.primaryColorDark),
        SizedBox(width: 8),
      ],
      Text(
        label,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      const Spacer(),
      Text(
        numberFormatter.format(amount),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: isTotal ? theme.colorScheme.secondary : theme.primaryColorDark,
        ),
      ),
    ],
  );
}
