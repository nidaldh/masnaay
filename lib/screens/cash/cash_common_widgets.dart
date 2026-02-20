import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:easy_localization/easy_localization.dart';

class CashLoadingWidget extends StatelessWidget {
  const CashLoadingWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: Sizes.width_60,
            height: Sizes.height_60,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
            ),
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'loading_cash_data'.tr(),
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class CashErrorWidget extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRefresh;

  const CashErrorWidget({
    Key? key,
    required this.errorMessage,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Container(
        margin: EdgeInsets.all(Sizes.paddingAll_16),
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(Sizes.radius_12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: Sizes.iconSize_48,
              color: Colors.red,
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              errorMessage,
              style: theme.textTheme.titleMedium?.copyWith(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_24),
            ElevatedButton.icon(
              icon: Icon(Icons.refresh),
              label: Text('retry'.tr()),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_24,
                  vertical: Sizes.paddingAll_16,
                ),
              ),
              onPressed: onRefresh,
            ),
          ],
        ),
      ),
    );
  }
}

class FinancialCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;
  final String subtitle;
  final bool isHighlighted;
  final Color? iconBackgroundColor;
  final int animationDelay;

  const FinancialCard({
    Key? key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.subtitle,
    this.isHighlighted = false,
    this.iconBackgroundColor,
    this.animationDelay = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: isHighlighted ? Sizes.elevation_4 : Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: isHighlighted
            ? BorderSide(color: color.withOpacity(0.3), width: Sizes.size_1)
            : BorderSide.none,
      ),
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          gradient: isHighlighted
              ? LinearGradient(
                  colors: [
                    color.withOpacity(0.05),
                    Colors.transparent,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: Sizes.iconSize_24,
                  ),
                ),
                SizedBox(width: Sizes.width_12),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              numberFormatter.format(amount),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isHighlighted ? color : null,
              ),
            ),
            SizedBox(height: Sizes.height_4),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyTransactionsView extends StatelessWidget {
  const EmptyTransactionsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.payment_outlined,
              size: Sizes.iconSize_60,
              color: Colors.grey[300],
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              'no_cash_transactions'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_8),
            Text(
              'no_cash_transactions_period'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class TransactionItem extends StatelessWidget {
  final CashTransaction transaction;
  final VoidCallback? onTap;
  final bool isDesktop;

  const TransactionItem({
    Key? key,
    required this.transaction,
    this.onTap,
    this.isDesktop = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transactionDetail = buildTransactionDetail(transaction);
    final formattedDate = dateFormatter.format(transaction.createdAt.toLocal());
    final transactionColor = getTransactionTypeColor(transaction);
    final bool isPositive = transaction.amount > 0;

    if (isDesktop) {
      return InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_12,
            horizontal: Sizes.paddingAll_16,
          ),
          child: Row(
            children: [
              Container(
                width: Sizes.width_8,
                height: Sizes.height_8,
                decoration: BoxDecoration(
                  color: transactionColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                flex: 2,
                child: Text(
                  transactionDetail,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              Expanded(
                child: Text(
                  formattedDate,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '${isPositive ? '+' : ''}${numberFormatter.format(transaction.amount)}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: isPositive ? Colors.green[700] : Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_8),
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      transactionDetail,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_8,
                      vertical: Sizes.paddingAll_4,
                    ),
                    decoration: BoxDecoration(
                      color: transactionColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    child: Text(
                      getTransactionType(transaction),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: transactionColor,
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
                    formattedDate,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    '${isPositive ? '+' : ''}${numberFormatter.format(transaction.amount)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: isPositive ? Colors.green[700] : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color getTransactionTypeColor(CashTransaction transaction) {
  if (transaction.expenseCategory != null) {
    return Colors.red;
  } else if (transaction.orderId != null) {
    return Colors.green[700]!;
  } else if (transaction.contactName != null) {
    return transaction.amount > 0 ? Colors.blue : Colors.amber[800]!;
  } else if (transaction.payableCheck != null ||
      transaction.receivableCheck != null) {
    return Colors.purple;
  } else {
    return Colors.grey[700]!;
  }
}
