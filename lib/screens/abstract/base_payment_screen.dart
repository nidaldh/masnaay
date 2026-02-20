import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/widgets/common/customer_autocomplete.dart';
import 'package:provider/provider.dart';

import 'package:mahaly/providers/payment_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';
import 'package:mahaly/widgets/sales/check_form.dart';

class BasePaymentScreen extends StatelessWidget {
  final PaymentProvider paymentProvider;
  final String title;
  final VoidCallback onSubmit;
  final bool isPayable;
  final Widget? discountWidget;
  final bool showCustomerAutocomplete;

  const BasePaymentScreen({
    super.key,
    required this.paymentProvider,
    required this.title,
    required this.onSubmit,
    this.isPayable = true,
    this.discountWidget,
    this.showCustomerAutocomplete = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ChangeNotifierProvider<PaymentProvider>.value(
      value: paymentProvider,
      child: Consumer<PaymentProvider>(
        builder: (context, provider, child) {
          return BaseScreen(
            title: title,
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  spacing: Sizes.paddingAll_15,
                  children: [
                    _SectionCard(
                      child: _buildPaymentSummary(theme, provider),
                    ),
                    buildPaymentMethodSelector(
                      theme,
                      provider,
                      provider.notifyListeners,
                    ),
                    if (showCustomerAutocomplete) CustomerAutocomplete(),
                    if (provider.selectedPaymentMethods
                        .contains(PaymentEnum.cash))
                      buildCashSection(
                        theme,
                        provider,
                        provider.notifyListeners,
                      ),
                    if (provider.selectedPaymentMethods
                            .contains(PaymentEnum.checks) &&
                        provider.availableChecks.isNotEmpty)
                      _buildChecksSection(theme, provider),
                    if (provider.selectedPaymentMethods
                        .contains(PaymentEnum.checks))
                      CheckForm(
                        paymentProvider: provider,
                        isPayable: isPayable,
                      ),
                    if (discountWidget != null) discountWidget!,
                    ElevatedButton.icon(
                      onPressed: onSubmit,
                      icon: const Icon(Icons.check),
                      label: const Text('انهاء'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.secondary,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, Sizes.height_50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Sizes.radius_10),
                        ),
                        elevation: Sizes.elevation_3,
                      ),
                    ),
                    SizedBox(height: Sizes.paddingAll_16),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentSummary(ThemeData theme, PaymentProvider provider) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'المجموع',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.primaryColorDark,
              ),
            ),
            Text(
              numberFormatter.format(provider.getUnpaidAmount),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'قيمة الدفعة',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.primaryColorDark,
              ),
            ),
            Text(
              numberFormatter.format(provider.paymentTotal),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        if (discountWidget != null && provider is SalesProvider)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الخصم',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.primaryColorDark,
                ),
              ),
              Text(
                numberFormatter.format(provider.discountAmount),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'المتبقي',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.primaryColorDark,
              ),
            ),
            Text(
              numberFormatter.format(provider.remainingAmount),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChecksSection(ThemeData theme, PaymentProvider provider) {
    // If no checks exist, show a placeholder
    if (provider.availableChecks.isEmpty) {
      return SizedBox.shrink();
    }

    // Otherwise, show an ExpansionTile containing available checks
    return ExpansionTile(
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
                // value: provider.selectedChecks.contains(check),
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
    );
  }
}

/// A simple card wrapper for consistent section styling
class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.cardColor.withValues(alpha: 0.95),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      elevation: Sizes.elevation_3,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: child,
      ),
    );
  }
}
