import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/screens/contact/contact_detail_base_mobile_layout.dart';
import 'package:mahaly/services/contact_api_service.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';
import 'package:mahaly/widgets/common/transactions_table_widget.dart';
import 'package:mahaly/screens/contact/customer_desktop_layout.dart';
import 'package:mahaly/widgets/contact/detail/contact_header_stats_row_widget.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

/// Mobile layout for customer detail screen
/// Optimized for smaller screens with a vertical scrolling layout
class CustomerDetailMobileLayout extends StatelessWidget {
  /// The contact being displayed
  final ContactModel contact;

  /// The contact provider for data
  final ContactProvider contactProvider;

  /// Callback for refreshing data
  final Future<void> Function() onRefresh;

  /// Callback for editing the contact
  final Future<void> Function() onEditContact;

  /// Callback for generating account statement
  final Future<void> Function() onGenerateStatement;
  static final Map<String, List<dynamic>> _mergedTransactionsCache = {};

  const CustomerDetailMobileLayout({
    super.key,
    required this.contact,
    required this.contactProvider,
    required this.onRefresh,
    required this.onEditContact,
    required this.onGenerateStatement,
  });

  @override
  Widget build(BuildContext context) {
    return ContactDetailBaseMobileLayout(
      contact: contact,
      onRefresh: onRefresh,
      headerDetails: _buildCustomerHeader(context),
      transactionsTabContent: _buildTransactionsTab(context),
      paymentsTabContent: _buildPaymentsTab(context),
    );
  }

  /// Builds the customer-specific header using ContactHeaderStatsRowWidget
  Widget _buildCustomerHeader(BuildContext context) {
    final totalSales = contactProvider.getTotalSales();
    final totalPayments = contactProvider.getTotalPayments();
    final colorScheme = Theme.of(context).colorScheme;

    return ContactHeaderStatsRowWidget(
      title1Key: 'totalSales',
      value1: totalSales,
      color1: colorScheme.primary,
      title2Key: 'total_payments',
      value2: totalPayments,
      color2: Colors.green,
    );
  }

  Future<List<dynamic>> fetchAndMergeTransactions(
      BuildContext context, String contactId) async {
    final contactProvider = context.read<ContactProvider>();

    final orders = await contactProvider.fetchOrdersWithoutNotifying(contactId);

    final purchases =
        await contactProvider.fetchPurchasesWithoutNotifying(contactId);

    final allTransactions = <dynamic>[...orders];

    if (purchases.isNotEmpty) {
      allTransactions.addAll(purchases);
    }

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

  /// Builds the transactions tab content for customers
  Widget _buildTransactionsTab(BuildContext context) {
    final theme = Theme.of(context);

    return FutureBuilder(
      future: fetchAndMergeTransactions(context, contact.id.toString()),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: Colors.red, size: 48),
                SizedBox(height: 16),
                Text(
                  'errorLoadingTransactions'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.red,
                  ),
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => {}, // No setState in StatelessWidget
                  child: Text('retry'.tr()),
                ),
              ],
            ),
          );
        }

        final transactions = snapshot.data ?? []; // Cast snapshot.data

        if (transactions.isEmpty) {
          return _buildEmptyState(
            context,
            icon: Icons.receipt_long,
            title: 'noTransactionsYet'.tr(),
            message: 'noCustomerTransactionsAddedYet'.tr(),
            buttonText: 'addTransaction'.tr(),
            buttonIcon: Icons.add_shopping_cart,
            onButtonPressed: () => navigateTo('/order-form', extra: contact),
          );
        }

        return TransactionsTableWidget(transactions: transactions);
      },
    );
  }

  /// Builds the payments tab content for customers
  Widget _buildPaymentsTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final payments = contactProvider.payments;
    final isLoading = contactProvider.isLoadingPayments;

    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (payments.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.payments,
        title: 'no_payments'.tr(),
        message: 'noCustomerPaymentsAddedYet'.tr(),
        buttonText: 'add_payment'.tr(),
        buttonIcon: Icons.add_circle_outline,
        onButtonPressed: () =>
            navigateTo('/add-contact-payment', extra: {'contact': contact}),
      );
    }

    return AnimationLimiter(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: PaymentsListWidget(
          payments: payments,
          deletePayment: (payment) async {
            try {
              await ContactApiService.deleteContactPayment(
                contactId: contact.id,
                paymentId: payment.id,
                paymentType: payment.type,
              );
              await contactProvider.getContactPayments(context, contact.id);
              await contactProvider.fetchContactDetails(context, contact.id);
            } catch (e, s) {
              ApiClient.logError(e, s);
            }
          },
        ),
      ),
    );
  }

  /// Builds a mini stat card for balance summary
  Widget _buildMiniStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Builds an empty state for tabs
  Widget _buildEmptyState(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
    required String buttonText,
    required IconData buttonIcon,
    required VoidCallback onButtonPressed,
  }) {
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
                color: colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: Sizes.iconSize_50,
                color: colorScheme.primary,
              ),
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: Sizes.height_8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: Sizes.height_24),
            ElevatedButton.icon(
              onPressed: onButtonPressed,
              icon: Icon(buttonIcon),
              label: Text(buttonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_20,
                  vertical: Sizes.paddingAll_12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
