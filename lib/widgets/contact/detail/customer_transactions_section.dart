import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/screens/contact/customer_desktop_layout.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/transactions_table_widget.dart';
import 'package:provider/provider.dart';

class CustomerTransactionsSection extends StatelessWidget {
  final ContactModel contact;
  final List<OrderModel> orders;
  static final Map<String, List<dynamic>> _mergedTransactionsCache = {};

  const CustomerTransactionsSection({
    super.key,
    required this.contact,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Table header with improved styling and semantics
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_20,
              vertical: Sizes.paddingAll_16,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Sizes.radius_12),
                topRight: Radius.circular(Sizes.radius_12),
              ),
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withOpacity(0.1),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.receipt_long, color: colorScheme.primary),
                    SizedBox(width: Sizes.width_10),
                    Text(
                      'المعاملات',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                // Optional: Add refresh or filter button here
              ],
            ),
          ),

          // Table content with orders and purchases
          Expanded(
            child: buildCustomerTransactionsTable(
              context,
              contact.id.toString(),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the transactions table with enhanced styling for a specific customer
  Widget buildCustomerTransactionsTable(
      BuildContext context, String contactId) {
    final theme = Theme.of(context);

    return FutureBuilder<List<dynamic>>(
      future: fetchAndMergeTransactions(context, contactId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: theme.colorScheme.primary),
                SizedBox(height: Sizes.height_16),
                Text(
                  'جاري تحميل المعاملات...',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: Sizes.iconSize_40,
                  ),
                  SizedBox(height: Sizes.height_16),
                  Text(
                    'حدث خطأ أثناء جلب البيانات',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        final transactions = snapshot.data ?? [];

        if (transactions.isEmpty) {
          return _buildEmptyTransactionsState(context);
        }

        return TransactionsTableWidget(transactions: transactions);
      },
    );
  }

  Widget _buildEmptyTransactionsState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_24),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long,
                size: Sizes.iconSize_60,
                color: colorScheme.primary.withOpacity(0.7),
              ),
            ),
            SizedBox(height: Sizes.height_20),
            Text(
              'لا توجد معاملات لهذا الزبون',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            SizedBox(height: Sizes.height_10),
            Text(
              'أضف معاملة جديدة لبدء التعاملات مع هذا الزبون',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<List<dynamic>> fetchAndMergeTransactions(
      BuildContext context, String contactId) async {
    final contactProvider = context.read<ContactProvider>();

    // Get orders using the new method that doesn't notify listeners
    final orders = await contactProvider.fetchOrdersWithoutNotifying(contactId);

    // Fetch purchases using the method that doesn't notify listeners
    final purchases =
        await contactProvider.fetchPurchasesWithoutNotifying(contactId);

    // Create a combined list of transactions (both orders and purchases)
    final allTransactions = <dynamic>[...orders];

    // Add purchases to the transactions list
    if (purchases.isNotEmpty) {
      allTransactions.addAll(purchases);
    }

    // Sort all transactions by date (newest first)
    allTransactions.sort((a, b) {
      DateTime dateA;
      DateTime dateB;

      if (a is OrderModel) {
        dateA = a.date;
      } else if (a is PurchaseModel) {
        dateA = DateTime.parse(a.date);
      } else {
        return 0;
      }

      if (b is OrderModel) {
        dateB = b.date;
      } else if (b is PurchaseModel) {
        dateB = DateTime.parse(b.date);
      } else {
        return 0;
      }

      return dateB.compareTo(dateA); // Descending order (newest first)
    });

    // Cache the result
    _mergedTransactionsCache[contactId] = allTransactions;

    return allTransactions;
  }
}
