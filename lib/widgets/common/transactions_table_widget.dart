import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';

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
    final colorScheme = theme.colorScheme;

    return Padding(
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
    );
  }

  /// Builds a list item for an order on mobile
  Widget _buildOrderListItem(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateFormat = DateFormat('yyyy-MM-dd');

    return ListTile(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '#${order.id}',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            numberFormatter.format(order.totalPrice),
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                'مبيعات',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Text(dateFormat.format(order.date)),
            ],
          ),
        ],
      ),
      trailing: IconButton(
        icon: Icon(
          Icons.visibility,
          color: colorScheme.primary,
          size: 20,
        ),
        onPressed: () => router.push(
          '/order/:id'.replaceFirst(':id', order.id.toString()),
          extra: {
            'orderId': order.id,
            'contactId': order.contactId,
          },
        ),
        tooltip: 'عرض',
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
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            numberFormatter.format(purchase.total),
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                'مشتريات',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Text(purchase.date),
            ],
          ),
        ],
      ),
      trailing: IconButton(
        icon: Icon(
          Icons.visibility,
          color: colorScheme.primary,
          size: 20,
        ),
        onPressed: () => router.push(
          '/vendor/${purchase.contactId}/purchase/${purchase.id}',
        ),
        tooltip: 'عرض',
      ),
    );
  }

  /// Builds a data table for merged transactions (desktop version)
  Widget _buildDesktopTransactionsTable(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      child: SingleChildScrollView(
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
          columnSpacing: 18,
          horizontalMargin: 16,
          headingRowHeight: 50,
          columns: [
            DataColumn(
              label: Text(
                'رقم',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'النوع',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'التاريخ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'المبلغ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              numeric: true,
            ),
            DataColumn(
              label: Text(
                'الإجراءات',
                style: TextStyle(fontWeight: FontWeight.bold),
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
    );
  }

  /// Build data row for an order
  DataRow _buildOrderDataRow(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateFormat = DateFormat('yyyy-MM-dd');

    return DataRow(
      cells: [
        DataCell(
          Text(
            '#${order.id}',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'مبيعات',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Text(
            dateFormat.format(order.date),
            style: theme.textTheme.bodyMedium,
          ),
        ),
        DataCell(
          Text(
            numberFormatter.format(order.totalPrice),
            style: TextStyle(
              fontWeight: FontWeight.bold,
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
                  size: 20,
                ),
                onPressed: () => router.push(
                  '/order/:id'.replaceFirst(':id', order.id.toString()),
                  extra: {
                    'orderId': order.id,
                    'contactId': order.contactId,
                  },
                ),
                splashRadius: 20,
                tooltip: 'عرض',
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build data row for a purchase
  DataRow _buildPurchaseDataRow(BuildContext context, PurchaseModel purchase) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DataRow(
      cells: [
        DataCell(
          Text(
            '#${purchase.id}',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'مشتريات',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Text(
            purchase.date,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        DataCell(
          Text(
            numberFormatter.format(purchase.total),
            style: TextStyle(
              fontWeight: FontWeight.bold,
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
                  size: 20,
                ),
                onPressed: () => router.push(
                  '/vendor/${purchase.contactId}/purchase/${purchase.id}',
                ),
                splashRadius: 20,
                tooltip: 'عرض',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
