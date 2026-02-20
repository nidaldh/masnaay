import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/cash/cash_common_widgets.dart';
import 'package:easy_localization/easy_localization.dart';

/// Widget for displaying financial summary cards
class CashFinancialSummaryWidget extends StatelessWidget {
  final double? income;
  final double? outcome;
  final double? totalCash;

  const CashFinancialSummaryWidget({
    super.key,
    required this.income,
    required this.outcome,
    required this.totalCash,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_32),
      child: SizedBox(
        height: Sizes.height_180,
        child: Row(
          children: [
            Expanded(
              child: FinancialCard(
                title: 'cashierIncome'.tr(),
                amount: income ?? 0,
                icon: Icons.trending_up,
                color: Colors.green,
                subtitle: 'cashierIncomeSubtitle'.tr(),
                iconBackgroundColor: Colors.green.withValues(alpha: 0.1),
              ),
            ),
            SizedBox(width: Sizes.width_24),
            Expanded(
              child: FinancialCard(
                title: 'cashierOutcome'.tr(),
                amount: outcome?.abs() ?? 0,
                icon: Icons.trending_down,
                color: Colors.red.shade700,
                subtitle: 'cashierOutcomeSubtitle'.tr(),
                iconBackgroundColor: Colors.red.withValues(alpha: 0.1),
              ),
            ),
            SizedBox(width: Sizes.width_24),
            Expanded(
              child: FinancialCard(
                title: 'cashierBalance'.tr(),
                amount: totalCash ?? 0,
                icon: Icons.account_balance_wallet,
                color: (totalCash ?? 0) >= 0 ? Colors.blue : Colors.red,
                subtitle: 'cashierBalanceSubtitle'.tr(),
                iconBackgroundColor: Colors.blue.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget for analytics section with transaction types and contacts
class CashAnalyticsSectionWidget extends StatelessWidget {
  final Widget transactionTypeAnalytics;
  final Widget contactAnalytics;
  final double height;

  const CashAnalyticsSectionWidget({
    super.key,
    required this.transactionTypeAnalytics,
    required this.contactAnalytics,
    this.height = 400,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_32),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            Expanded(child: transactionTypeAnalytics),
            SizedBox(width: Sizes.width_24),
            Expanded(child: contactAnalytics),
          ],
        ),
      ),
    );
  }
}

/// Combined widget for all summary components
class CashDashboardSummaryWidget extends StatelessWidget {
  final double? income;
  final double? outcome;
  final double? totalCash;
  final Widget transactionTypeAnalytics;
  final Widget contactAnalytics;

  const CashDashboardSummaryWidget({
    super.key,
    required this.income,
    required this.outcome,
    required this.totalCash,
    required this.transactionTypeAnalytics,
    required this.contactAnalytics,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CashAnalyticsSectionWidget(
          transactionTypeAnalytics: transactionTypeAnalytics,
          contactAnalytics: contactAnalytics,
        ),
        CashFinancialSummaryWidget(
          income: income,
          outcome: outcome,
          totalCash: totalCash,
        ),
      ],
    );
  }
}
