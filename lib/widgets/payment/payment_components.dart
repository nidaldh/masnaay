import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/providers/sales_provider.dart'; // Keep SalesProvider import for the cast
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

/// Shared payment components and utilities for use across different payment layouts.
/// This contains extracted common code from desktop and mobile payment layouts
/// to improve maintainability and reduce code duplication.

/// Builds a payment summary section with total, payment amount, discount, and remaining
Widget buildPaymentSummary(ThemeData theme, BasePaymentProvider provider,
    {bool useIcons = true}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'ملخص الدفع',
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.primaryColorDark,
        ),
      ),
      SizedBox(height: Sizes.paddingAll_12),
      buildSummaryRow(
        'المجموع',
        provider.getUnpaidAmount,
        theme,
        isTotal: true,
        icon: useIcons ? Icons.calculate : null,
      ),
      buildSummaryRow(
        'قيمة الدفعة',
        provider.paymentTotal,
        theme,
        icon: useIcons ? Icons.payments : null,
      ),
      // Safely access discountAmount only if the provider is a SalesProvider
      if (provider is SalesProvider) // Check the type
        ...[
        // Use spread operator for conditional inclusion
        if ((provider).discountAmount >
            0) // Explicitly cast and check discount amount
          buildSummaryRow(
            'الخصم',
            (provider).discountAmount, // Explicitly cast and access
            theme,
            icon: useIcons ? Icons.discount : null,
          ),
      ],
      if (useIcons) const Divider(),
      buildSummaryRow(
        'المتبقي',
        provider.remainingAmount,
        theme,
        isRemaining: true,
        icon: useIcons ? Icons.account_balance : null,
      ),
    ],
  );
}

/// Builds a summary row with label, amount, and optional icon
Widget buildSummaryRow(String label, num amount, ThemeData theme,
    {bool isTotal = false, bool isRemaining = false, IconData? icon}) {
  Color textColor = theme.primaryColor;
  if (isTotal) {
    textColor = theme.colorScheme.error;
  } else if (isRemaining) {
    textColor = amount <= 0 ? Colors.green : theme.primaryColor;
  }

  return Padding(
    padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 20, color: theme.primaryColorDark.withOpacity(0.7)),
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

/// Builds a section for displaying available checks
Widget buildChecksSection(ThemeData theme, BasePaymentProvider provider) {
  // Use the new interface
  // If no checks exist, show a placeholder
  if (provider.availableChecks.isEmpty) {
    return buildEmptyStateWidget(
      icon: Icons.check_circle,
      message: 'لا توجد شيكات متاحة حالياً',
      theme: theme,
    );
  }

  // Otherwise, show an ExpansionTile containing available checks
  return Card(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Sizes.radius_10),
    ),
    margin: EdgeInsets.zero,
    child: ExpansionTile(
      initiallyExpanded: false,
      title: Text(
        'الشيكات المتاحة',
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.primaryColorDark,
        ),
      ),
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.availableChecks.length,
          itemBuilder: (context, index) {
            final check = provider.availableChecks[index];
            final dueDate = dateFormatter.format(check.dueDate!);

            return Card(
              margin: EdgeInsets.symmetric(
                horizontal: Sizes.paddingAll_8,
                vertical: Sizes.paddingAll_5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
              child: CheckboxListTile(
                title: Text('رقم الشيك: ${check.checkNumber}'),
                subtitle: Text(
                  'المبلغ: ${numberFormatter.format(check.amount)}\n'
                  'البنك: ${check.bank?.nameAr}\n'
                  'المصدر: ${check.issuerName}\n'
                  'تاريخ الاستحقاق: $dueDate',
                ),
                value: provider.selectedChecks.containsKey(check.id),
                onChanged: (bool? selected) {
                  if (selected == true) {
                    provider.selectCheck(check);
                  } else {
                    provider.unSelectCheck(check.id);
                  }
                },
              ),
            );
          },
        ),
      ],
    ),
  );
}

/// Enhanced version of check section with better visual design for desktop
Widget buildEnhancedChecksSection(
    ThemeData theme, BasePaymentProvider provider) {
  // Use the new interface
  // If no checks exist, show a placeholder
  if (provider.availableChecks.isEmpty) {
    return buildEmptyStateWidget(
      icon: Icons.check_circle,
      message: 'لا توجد شيكات متاحة حالياً',
      theme: theme,
    );
  }

  return Container(
    constraints: const BoxConstraints(maxHeight: 400),
    child: ListView.builder(
      shrinkWrap: true,
      itemCount: provider.availableChecks.length,
      itemBuilder: (context, index) {
        final check = provider.availableChecks[index];
        final dueDate = dateFormatter.format(check.dueDate!);
        final isSelected = provider.selectedChecks.containsKey(check.id);

        return Card(
          margin: EdgeInsets.only(bottom: Sizes.paddingAll_10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
            side: BorderSide(
              color:
                  isSelected ? theme.colorScheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          elevation: isSelected ? 3 : 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
            onTap: () {
              if (isSelected) {
                provider.unSelectCheck(check.id);
              } else {
                provider.selectCheck(check);
              }
            },
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_10),
              child: Row(
                children: [
                  // Checkbox area
                  Checkbox(
                    value: isSelected,
                    onChanged: (selected) {
                      if (selected == true) {
                        provider.selectCheck(check);
                      } else {
                        provider.unSelectCheck(check.id);
                      }
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  SizedBox(width: Sizes.paddingAll_10),

                  // Check details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'رقم الشيك: ${check.checkNumber}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            buildCheckAmountBadge(
                              amount: check.amount,
                              theme: theme,
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.account_balance,
                                size: 16,
                                color: theme.primaryColorDark.withOpacity(0.6)),
                            SizedBox(width: 4),
                            Text('البنك: ${check.bank?.nameAr ?? "غير محدد"}'),
                            SizedBox(width: 16),
                            Icon(Icons.person,
                                size: 16,
                                color: theme.primaryColorDark.withOpacity(0.6)),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'المصدر: ${check.issuerName}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 16,
                                color: theme.primaryColorDark.withOpacity(0.6)),
                            SizedBox(width: 4),
                            Text('تاريخ الاستحقاق: $dueDate'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Section card with consistent styling and animation
class SectionCard extends StatelessWidget {
  final Widget child;
  final Color? color;

  const SectionCard({
    super.key,
    required this.child,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: color ?? theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      elevation: 2,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: child,
      ),
    );
  }
}

/// Section header with consistent styling and optional icon
class SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final ThemeData theme;

  const SectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 24,
          color: theme.primaryColor,
        ),
        SizedBox(width: Sizes.paddingAll_10),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.primaryColorDark,
          ),
        ),
      ],
    );
  }
}

/// Empty state widget for when there's no data to show
Widget buildEmptyStateWidget({
  required IconData icon,
  required String message,
  required ThemeData theme,
}) {
  return Center(
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 48,
            color: theme.primaryColorDark.withOpacity(0.3),
          ),
          SizedBox(height: Sizes.paddingAll_10),
          Text(
            message,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.primaryColorDark.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

/// Badge displaying check amount with proper formatting
Widget buildCheckAmountBadge({
  required num amount,
  required ThemeData theme,
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: Sizes.paddingAll_10,
      vertical: Sizes.paddingAll_5,
    ),
    decoration: BoxDecoration(
      color: theme.colorScheme.secondary.withOpacity(0.1),
      borderRadius: BorderRadius.circular(Sizes.radius_10),
      border: Border.all(
        color: theme.colorScheme.secondary.withOpacity(0.3),
        width: 1,
      ),
    ),
    child: Text(
      numberFormatter.format(amount),
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.secondary,
      ),
    ),
  );
}

/// Builds a styled submit button for payment screens
Widget buildSubmitButton({
  required ThemeData theme,
  required BuildContext context,
  required VoidCallback onSubmit,
  required String label,
  double? height,
  IconData icon = Icons.check_circle,
}) {
  return ElevatedButton.icon(
    onPressed: onSubmit,
    icon: Icon(icon, size: 24),
    label: Text(
      label,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: theme.colorScheme.secondary,
      foregroundColor: Colors.white,
      minimumSize: Size(double.infinity, height ?? Sizes.height_50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      elevation: 4,
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
    ),
  );
}

/// Builds a payment method summary with row for each method type
Widget buildPaymentMethodSummary(
    ThemeData theme, BasePaymentProvider provider) {
  // Use the new interface
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (provider.selectedPaymentMethods.contains(PaymentEnum.cash) &&
          provider.getCashAmount > 0) ...[
        buildMethodRow(
          'المبلغ النقدي',
          provider.getCashAmount,
          theme,
          icon: Icons.money,
        ),
        SizedBox(height: Sizes.paddingAll_8),
      ],
      if (provider.selectedPaymentMethods.contains(PaymentEnum.checks) &&
          provider.checksTotal > 0) ...[
        buildMethodRow(
          'مجموع الشيكات',
          provider.checksTotal,
          theme,
          icon: Icons.check_circle,
        ),
        SizedBox(height: Sizes.paddingAll_8),
      ],
      const Divider(),
      buildMethodRow(
        'المجموع الكلي للدفع',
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
