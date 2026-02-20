import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/vendor/payment_model.dart';

import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/providers/contact_payment_provider.dart';
import 'package:mahaly/providers/sales_provider.dart'; // Keep SalesProvider import for the cast
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

Widget buildPaymentSummary(ThemeData theme, BasePaymentProvider provider,
    {bool useIcons = true}) {
  if (provider.selectedContact == null && provider.unpaidAmount == 0) {
    return buildEmptyStateWidget(
      icon: Icons.info,
      message: 'يرجى اختيار زبون أولاً',
      theme: theme,
    );
  }
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionHeader(
        title: 'ملخص الحركة',
        icon: Icons.summarize,
        theme: theme,
      ),
      const Divider(),
      if (provider.selectedContact != null &&
          provider is ContactPaymentProvider)
        buildSummaryRow(
          provider.selectedContact!.hasDebit ? 'المديونية' : 'الرصيد',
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
          'المبلغ المطلوب',
          provider.unpaidAmount,
          theme,
          valueColor: provider.selectedContact!.hasCredit
              ? Colors.red
              : provider.selectedContact!.hasDebit
                  ? Colors.green
                  : null,
        ),
      if (provider.selectedContact == null)
        buildSummaryRow(
          'المبلغ غير المدفوع',
          provider.unpaidAmount,
          theme,
          isTotal: true,
        ),
      if (provider.selectedContact != null &&
          provider is! ContactPaymentProvider &&
          provider.selectedContact!.hasCredit)
        buildSummaryRow(
          'الرصيد المستخدم',
          provider.contactCredit,
          theme,
          isRemaining: true,
        ),
      if (provider.paymentTotal > 0) ...[
        buildSummaryRow(
          'قيمة الدفعة',
          provider.paymentTotal,
          theme,
        ),
        if (provider.selectedContact != null &&
            provider is ContactPaymentProvider)
          buildSummaryRow(
            'الرصيد الجديد',
            provider.newBalance,
            theme,
            isRemaining: true,
          )
        else
          buildSummaryRow(
            'المتبقي',
            provider.newBalance,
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
  if (provider.availableChecks.isEmpty &&
      provider.paymentDirection == PaymentDirection.pay) {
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
          );
        },
      ));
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
  ));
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

Widget buildPaymentMethodSummary(
    ThemeData theme, BasePaymentProvider provider) {
  // Use the new interface
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (provider.getCashAmount > 0) ...[
        buildMethodRow(
          'المبلغ النقدي',
          provider.getCashAmount,
          theme,
          icon: Icons.money,
        ),
        SizedBox(height: Sizes.paddingAll_8),
      ],
      if (provider.getChecksTotal > 0) ...[
        buildMethodRow(
          'مجموع الشيكات',
          provider.getChecksTotal,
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

class CashPaymentSection extends StatelessWidget {
  final BasePaymentProvider provider;
  final PaymentDirection mode;

  const CashPaymentSection({
    Key? key,
    required this.provider,
    required this.mode,
  }) : super(key: key);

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
                  'المبلغ النقدي',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CustomizedInputField(
              controller: provider.cashAmountController,
              labelText: 'أدخل المبلغ النقدي',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget for check payment section
class CheckPaymentSection extends StatelessWidget {
  final BasePaymentProvider provider;
  final PaymentDirection mode;

  const CheckPaymentSection({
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'الشيكات',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Show list of entered checks
            if (provider.checks.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.checks.length,
                itemBuilder: (context, index) {
                  final check = provider.checks[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text('رقم الشيك: ${check.checkNumber}'),
                      subtitle: Text(
                        'المبلغ: ${numberFormatter.format(check.amount)}\n'
                        'البنك: ${check.bank?.nameAr ?? ''}\n'
                        'تاريخ الاستحقاق: ${check.dueDate != null ? dateFormatter.format(check.dueDate!) : ''}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => provider.removeCheck(index),
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
