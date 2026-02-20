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
                title: 'cashier_income'.tr(),
                amount: income ?? 0,
                icon: Icons.trending_up,
                color: Colors.green,
                subtitle: 'cashier_income_subtitle'.tr(),
                iconBackgroundColor: Colors.green.withOpacity(0.1),
              ),
            ),
            SizedBox(width: Sizes.width_24),
            Expanded(
              child: FinancialCard(
                title: 'cashier_outcome'.tr(),
                amount: outcome?.abs() ?? 0,
                icon: Icons.trending_down,
                color: Colors.red.shade700,
                subtitle: 'cashier_outcome_subtitle'.tr(),
                iconBackgroundColor: Colors.red.withOpacity(0.1),
              ),
            ),
            SizedBox(width: Sizes.width_24),
            Expanded(
              child: FinancialCard(
                title: 'cashier_balance'.tr(),
                amount: totalCash ?? 0,
                icon: Icons.account_balance_wallet,
                color: (totalCash ?? 0) >= 0 ? Colors.blue : Colors.red,
                subtitle: 'cashier_balance_subtitle'.tr(),
                iconBackgroundColor: Colors.blue.withOpacity(0.1),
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
