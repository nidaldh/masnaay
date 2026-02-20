import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:easy_localization/easy_localization.dart';

class CashAnalyticsComponents {
  /// Gets transaction type totals
  static Map<String, double> getTransactionTypeTotals(
      List<CashTransaction> transactions) {
    final Map<String, double> totals = {};
    for (final transaction in transactions) {
      final type = getTransactionTypeLabel(transaction);
      totals[type] = (totals[type] ?? 0) + transaction.amount;
    }
    return totals;
  }

  /// Gets contact totals
  static Map<String, Map<String, double>> getContactTotals(
      List<CashTransaction> transactions) {
    final Map<String, Map<String, double>> contactTotals = {};

    for (final transaction in transactions) {
      final contactName = getContactName(transaction);
      if (contactName.isNotEmpty && contactName != 'no_contact'.tr()) {
        contactTotals[contactName] ??= {'paid': 0.0, 'received': 0.0};

        if (transaction.amount > 0) {
          contactTotals[contactName]!['received'] =
              (contactTotals[contactName]!['received'] ?? 0) +
                  transaction.amount;
        } else {
          contactTotals[contactName]!['paid'] =
              (contactTotals[contactName]!['paid'] ?? 0) +
                  transaction.amount.abs();
        }
      }
    }

    return contactTotals;
  }

  /// Gets transaction type label
  static String getTransactionTypeLabel(CashTransaction transaction) {
    switch (transaction.type) {
      case CashTransactionType.salePayment:
        return 'transaction_type_sale_payment'.tr();
      case CashTransactionType.expense:
        return 'transaction_type_expense'.tr();
      case CashTransactionType.deposit:
        return 'transaction_type_deposit'.tr();
      case CashTransactionType.withdrawal:
        return 'transaction_type_withdrawal'.tr();
      case CashTransactionType.payableCheck:
        return 'transaction_type_payable_check'.tr();
      case CashTransactionType.receivableCheck:
        return 'transaction_type_receivable_check'.tr();
      default:
        return 'transaction_type_other'.tr();
    }
  }

  /// Gets contact name
  static String getContactName(CashTransaction transaction) {
    if (transaction.contact != null) {
      return transaction.contact!.name;
    }
    return 'no_contact'.tr();
  }

  /// Formats amount using the number formatter
  static String formatAmount(double amount) {
    return numberFormatter.format(amount);
  }
}

/// Widget for displaying transaction type analytics
class TransactionTypeAnalyticsWidget extends StatelessWidget {
  final List<CashTransaction> transactions;
  final bool showFilteredData;

  const TransactionTypeAnalyticsWidget({
    super.key,
    required this.transactions,
    this.showFilteredData = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeTotals =
        CashAnalyticsComponents.getTransactionTypeTotals(transactions);
    final sortedTypes = typeTotals.entries.toList()
      ..sort((a, b) => b.value.abs().compareTo(a.value.abs()));

    return Card(
      elevation: Sizes.elevation_2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Sizes.radius_12),
                  ),
                  child: Icon(
                    Icons.analytics_outlined,
                    color: Colors.blue,
                    size: Sizes.iconSize_24,
                  ),
                ),
                SizedBox(width: Sizes.width_16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'transaction_types_analysis'.tr(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'transaction_breakdown'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (sortedTypes.isEmpty)
                      Center(
                        child: Text(
                          'no_transactions_found'.tr(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...sortedTypes.take(8).map((entry) => Padding(
                            padding: EdgeInsets.only(bottom: Sizes.height_12),
                            child: _TypeAnalyticsItem(
                              type: entry.key,
                              amount: entry.value,
                            ),
                          )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget for displaying contact analytics
class ContactAnalyticsWidget extends StatelessWidget {
  final List<CashTransaction> transactions;
  final bool showFilteredData;

  const ContactAnalyticsWidget({
    super.key,
    required this.transactions,
    this.showFilteredData = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contactTotals =
        CashAnalyticsComponents.getContactTotals(transactions);
    final sortedContacts = contactTotals.entries.toList()
      ..sort((a, b) {
        final aTotal = (a.value['received'] ?? 0) + (a.value['paid'] ?? 0);
        final bTotal = (b.value['received'] ?? 0) + (b.value['paid'] ?? 0);
        return bTotal.compareTo(aTotal);
      });

    return Card(
      elevation: Sizes.elevation_2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Sizes.radius_12),
                  ),
                  child: Icon(
                    Icons.people_outlined,
                    color: Colors.purple,
                    size: Sizes.iconSize_24,
                  ),
                ),
                SizedBox(width: Sizes.width_16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'contact_analysis'.tr(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'contact_breakdown'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (sortedContacts.isEmpty)
                      Center(
                        child: Text(
                          'no_transactions_found'.tr(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...sortedContacts.take(5).map((entry) => Padding(
                            padding: EdgeInsets.only(bottom: Sizes.height_12),
                            child: _ContactAnalyticsItem(
                              contactName: entry.key,
                              totals: entry.value,
                            ),
                          )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Private widget for type analytics items
class _TypeAnalyticsItem extends StatelessWidget {
  final String type;
  final double amount;

  const _TypeAnalyticsItem({
    required this.type,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPositive = amount > 0;
    final color = isPositive ? Colors.green : Colors.red;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(
            isPositive ? Icons.trending_up : Icons.trending_down,
            color: color,
            size: Sizes.iconSize_20,
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Text(
              type,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            CashAnalyticsComponents.formatAmount(amount),
            style: theme.textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Private widget for contact analytics items
class _ContactAnalyticsItem extends StatelessWidget {
  final String contactName;
  final Map<String, double> totals;

  const _ContactAnalyticsItem({
    required this.contactName,
    required this.totals,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paid = totals['paid'] ?? 0.0;
    final received = totals['received'] ?? 0.0;
    final balance = received - paid;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: theme.dividerColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: theme.primaryColor.withOpacity(0.1),
                child: Icon(
                  Icons.person,
                  color: theme.primaryColor,
                  size: 16,
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: Text(
                  contactName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'balance'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                CashAnalyticsComponents.formatAmount(balance),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
