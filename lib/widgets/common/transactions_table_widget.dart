import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

/// A reusable widget for displaying a table of merged transactions
/// (both orders and purchases) with consistent styling
class TransactionsTableWidget extends StatelessWidget {
  /// The list of transactions to display (can be mix of OrderModel and PurchaseModel)
  final List<dynamic> transactions;

  const TransactionsTableWidget({
    super.key,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobileBuilder: (context) => _buildMobileTransactionsList(context),
      desktopBuilder: (context) => _buildDesktopTransactionsTable(context),
    );
  }

  /// Builds a mobile-friendly list view for transactions
  Widget _buildMobileTransactionsList(BuildContext context) {
    final theme = Theme.of(context);
    final orderCount = transactions.where((t) => t is OrderModel).length;
    final purchaseCount = transactions.where((t) => t is PurchaseModel).length;
    final totalOrdersAmount = _calculateTotalOrders();
    final totalPurchasesAmount = _calculateTotalPurchases();

    return Column(
      children: [
        // Summary section at the top
        _buildTransactionsSummary(
          context,
          orderCount,
          purchaseCount,
          totalOrdersAmount,
          totalPurchasesAmount,
        ),

        // Transactions list
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_8),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: transactions.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final transaction = transactions[index];

                if (transaction is OrderModel) {
                  return _buildOrderListItem(context, transaction);
                } else if (transaction is PurchaseModel) {
                  return _buildPurchaseListItem(context, transaction);
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Builds a summary section for transactions showing totals
  Widget _buildTransactionsSummary(
    BuildContext context,
    int orderCount,
    int purchaseCount,
    double totalOrdersAmount,
    double totalPurchasesAmount,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_8),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: colorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                color: colorScheme.primary,
                size: Sizes.iconSize_20,
              ),
              SizedBox(width: Sizes.width_8),
              Text(
                'transactions_summary'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_12),
          Row(
            children: [
              // Sales summary
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            color: colorScheme.primary,
                            size: Sizes.iconSize_16,
                          ),
                          SizedBox(width: Sizes.width_4),
                          Text(
                            'sales'.tr(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Sizes.height_4),
                      Text(
                        numberFormatter.format(totalOrdersAmount),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: Sizes.height_2),
                      Text(
                        'transactions_count'.tr(args: [orderCount.toString()]),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(width: Sizes.width_12),

              // Purchases summary
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            color: Colors.green,
                            size: Sizes.iconSize_16,
                          ),
                          SizedBox(width: Sizes.width_4),
                          Text(
                            'purchases'.tr(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Sizes.height_4),
                      Text(
                        numberFormatter.format(totalPurchasesAmount),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      SizedBox(height: Sizes.height_2),
                      Text(
                        'transactions_count'
                            .tr(args: [purchaseCount.toString()]),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds a list item for an order on mobile
  Widget _buildOrderListItem(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '#${order.id}',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            numberFormatter.format(order.totalPrice),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: Sizes.height_4),
          Row(
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: Sizes.iconSize_16,
                color: colorScheme.primary,
              ),
              SizedBox(width: Sizes.width_4),
              Text(
                'sales'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: Sizes.width_8),
              Text(
                dateFormatter.format(order.date),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
      trailing: IconButton(
        icon: Icon(
          Icons.visibility,
          color: colorScheme.primary,
          size: Sizes.iconSize_20,
        ),
        onPressed: () => router.push(
          '/order/:id'.replaceFirst(':id', order.id.toString()),
          extra: {
            'orderId': order.id,
            'contactId': order.contactId,
          },
        ),
        tooltip: 'view'.tr(),
        splashRadius: Sizes.size_20,
      ),
    );
  }

  /// Builds a list item for a purchase on mobile
  Widget _buildPurchaseListItem(BuildContext context, PurchaseModel purchase) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '#${purchase.id}',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            numberFormatter.format(purchase.total),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: Sizes.height_4),
          Row(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: Sizes.iconSize_16,
                color: Colors.green,
              ),
              SizedBox(width: Sizes.width_4),
              Text(
                'purchases'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: Sizes.width_8),
              Text(
                purchase.date,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
      trailing: IconButton(
        icon: Icon(
          Icons.visibility,
          color: colorScheme.primary,
          size: Sizes.iconSize_20,
        ),
        onPressed: () => router.push(
          '/vendor/${purchase.contactId}/purchase/${purchase.id}',
        ),
        tooltip: 'view'.tr(),
        splashRadius: Sizes.size_20,
      ),
    );
  }

  /// Builds a data table for merged transactions (desktop version)
  Widget _buildDesktopTransactionsTable(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final orderCount = transactions.where((t) => t is OrderModel).length;
    final purchaseCount = transactions.where((t) => t is PurchaseModel).length;
    final totalOrdersAmount = _calculateTotalOrders();
    final totalPurchasesAmount = _calculateTotalPurchases();

    return Column(
      children: [
        // Summary section at the top
        _buildDesktopTransactionsSummary(
          context,
          orderCount,
          purchaseCount,
          totalOrdersAmount,
          totalPurchasesAmount,
        ),

        // Transactions table
        Expanded(
          child: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  colorScheme.surfaceContainerHighest.withAlpha(3),
                ),
                dataRowColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return colorScheme.primary.withAlpha(8);
                  }
                  return null;
                }),
                columnSpacing: Sizes.size_16,
                horizontalMargin: Sizes.horizontal_16,
                headingRowHeight: Sizes.height_50,
                columns: [
                  DataColumn(
                    label: Text(
                      'id'.tr(),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'date'.tr(),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'sales'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    numeric: true,
                  ),
                  DataColumn(
                    label: Text(
                      'purchases'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    numeric: true,
                  ),
                  DataColumn(
                    label: Text(
                      'actions'.tr(),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows: transactions.map((transaction) {
                  if (transaction is OrderModel) {
                    return _buildOrderDataRow(context, transaction);
                  }
                  // Handle Purchase object
                  else if (transaction is PurchaseModel) {
                    return _buildPurchaseDataRow(context, transaction);
                  }
                  // Fallback (shouldn't happen)
                  return DataRow(cells: [
                    DataCell(Text('')),
                    DataCell(Text('')),
                    DataCell(Text('')),
                    DataCell(Text('')),
                    DataCell(Text('')),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds a desktop summary section showing transaction totals
  Widget _buildDesktopTransactionsSummary(
    BuildContext context,
    int orderCount,
    int purchaseCount,
    double totalOrdersAmount,
    double totalPurchasesAmount,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.fromLTRB(
        Sizes.paddingAll_16,
        Sizes.paddingAll_16,
        Sizes.paddingAll_16,
        Sizes.paddingAll_12,
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        border: Border.all(
          color: colorScheme.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          // Title and icon
          Icon(
            Icons.summarize_outlined,
            color: colorScheme.primary,
            size: Sizes.iconSize_24,
          ),
          SizedBox(width: Sizes.width_12),
          Text(
            'transactions_summary'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(width: Sizes.width_32),

          // Divider
          Container(
            height: Sizes.height_40,
            width: 1,
            color: colorScheme.outlineVariant.withOpacity(0.3),
          ),

          SizedBox(width: Sizes.width_32),

          // Sales summary
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
                child: Icon(
                  Icons.shopping_cart_outlined,
                  color: colorScheme.primary,
                  size: Sizes.iconSize_16,
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'sales'.tr(args: [orderCount.toString()]),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  SizedBox(height: Sizes.height_4),
                  Text(
                    numberFormatter.format(totalOrdersAmount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(width: Sizes.width_32),

          // Purchases summary
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: Colors.green,
                  size: Sizes.iconSize_16,
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'purchases'.tr(args: [purchaseCount.toString()]),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  SizedBox(height: Sizes.height_4),
                  Text(
                    numberFormatter.format(totalPurchasesAmount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),

          Spacer(),

          // Net balance
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_16,
              vertical: Sizes.paddingAll_12,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(Sizes.radius_8),
              border: Border.all(
                color: (totalOrdersAmount - totalPurchasesAmount) >= 0
                    ? colorScheme.primary
                    : Colors.green,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'net_balance'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: Sizes.height_4),
                Text(
                  numberFormatter
                      .format(totalOrdersAmount - totalPurchasesAmount),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: (totalOrdersAmount - totalPurchasesAmount) >= 0
                        ? colorScheme.primary
                        : Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildOrderDataRow(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DataRow(
      cells: [
        DataCell(
          Text(
            '#${order.id}',
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(
          Text(
            dateFormatter.format(order.date),
            style: theme.textTheme.bodyMedium,
          ),
        ),
        // Sales column - showing amount for orders
        DataCell(
          Text(
            numberFormatter.format(order.totalPrice),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
        ),
        // Purchases column - empty for orders
        DataCell(SizedBox.shrink()),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  Icons.visibility,
                  color: colorScheme.primary,
                  size: Sizes.iconSize_20,
                ),
                onPressed: () => router.push(
                  '/order/:id'.replaceFirst(':id', order.id.toString()),
                  extra: {
                    'orderId': order.id,
                    'contactId': order.contactId,
                  },
                ),
                splashRadius: Sizes.size_20,
                tooltip: 'view'.tr(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  DataRow _buildPurchaseDataRow(BuildContext context, PurchaseModel purchase) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DataRow(
      cells: [
        DataCell(
          Text(
            '#${purchase.id}',
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(
          Text(
            purchase.date,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        // Sales column - empty for purchases
        DataCell(SizedBox.shrink()),
        // Purchases column - showing amount for purchases
        DataCell(
          Text(
            numberFormatter.format(purchase.total),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  Icons.visibility,
                  color: colorScheme.primary,
                  size: Sizes.iconSize_20,
                ),
                onPressed: () => router.push(
                  '/vendor/${purchase.contactId}/purchase/${purchase.id}',
                ),
                splashRadius: Sizes.size_20,
                tooltip: 'view'.tr(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  double _calculateTotalOrders() {
    return transactions.fold<double>(
      0.0,
      (sum, transaction) =>
          sum + (transaction is OrderModel ? transaction.totalPrice : 0),
    );
  }

  double _calculateTotalPurchases() {
    return transactions.fold<double>(
      0.0,
      (sum, transaction) =>
          sum + (transaction is PurchaseModel ? transaction.total : 0),
    );
  }
}
