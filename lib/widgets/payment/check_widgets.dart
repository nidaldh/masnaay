import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/payment/payment_ui_components.dart';

/// Builds a section for displaying available checks
Widget buildChecksSection(ThemeData theme, BasePaymentProvider provider) {
  // If no checks exist, show a placeholder
  if (provider.availableChecks.isEmpty &&
      provider.paymentDirection == PaymentDirection.pay) {
    return buildEmptyStateWidget(
      icon: Icons.check_circle,
      message: 'noChecksAvailable'.tr(),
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
        'availableChecksTitle'.tr(),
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
                title: Text('${'checkNumber'.tr()}: ${check.checkNumber}'),
                subtitle: Text(
                  '${'amount'.tr()}: ${numberFormatter.format(check.amount)}\n'
                  '${'bank'.tr()}: ${check.bank?.nameAr}\n'
                  '${'checkSource'.tr()}: ${check.issuerName}'
                  '${'dueDate'.tr()}: $dueDate',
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
  // If no checks exist, show a placeholder
  if (provider.availableChecks.isEmpty) {
    return SizedBox.shrink();
    return buildEmptyStateWidget(
      icon: Icons.check_circle,
      message: 'noChecksAvailable'.tr(),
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
                              '${'checkNumber'.tr()}: ${check.checkNumber}',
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
                                color: theme.primaryColorDark.withAlpha(60)),
                            SizedBox(width: 4),
                            Text(
                                '${'bank'.tr()}: ${check.bank?.nameAr ?? "غير محدد"}'),
                            SizedBox(width: 16),
                            Icon(Icons.person,
                                size: 16,
                                color: theme.primaryColorDark.withAlpha(60)),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${'checkSource'.tr()}: ${check.issuerName}',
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
                                color: theme.primaryColorDark.withAlpha(60)),
                            SizedBox(width: 4),
                            Text('${'dueDate'.tr()}: $dueDate'),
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
                  'checks'.tr(),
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
                      title:
                          Text('${'checkNumber'.tr()}: ${check.checkNumber}'),
                      subtitle: Text(
                        '${'amount'.tr()}: ${numberFormatter.format(check.amount)}\n'
                        '${'bank'.tr()}: ${check.bank?.nameAr ?? ''}\n'
                        '${'dueDate'.tr()}: ${check.dueDate != null ? dateFormatter.format(check.dueDate!) : ''}',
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
