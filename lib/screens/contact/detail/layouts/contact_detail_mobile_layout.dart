import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/screens/contact/detail/widgets/contact_detail_base_mobile_widget.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';
import 'package:mahaly/widgets/common/transactions_table_widget.dart';
import 'package:mahaly/screens/contact/detail/widgets/contact_header_stats_row_widget.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

/// Unified mobile layout for both Customer and Vendor contact types
class ContactDetailMobileLayout extends StatelessWidget {
  final ContactModel contact;
  final ContactProvider contactProvider;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onEditContact;

  // Vendor-specific optional actions
  final VoidCallback? onAddPurchase;
  final VoidCallback? onAddPayment;
  final VoidCallback? onAddCustomerOrder;
  final Function(PaymentModel)? onDeletePayment;

  const ContactDetailMobileLayout({
    super.key,
    required this.contact,
    required this.contactProvider,
    required this.onRefresh,
    required this.onEditContact,
    this.onAddPurchase,
    this.onAddPayment,
    this.onAddCustomerOrder,
    this.onDeletePayment,
  });

  bool get _isCustomer => contact.type == ContactType.customer;

  @override
  Widget build(BuildContext context) {
    return ContactDetailBaseMobileWidget(
      contact: contact,
      onRefresh: onRefresh,
      headerDetails: _buildHeader(context),
      transactionsTabContent: _buildTransactionsTab(context),
      paymentsTabContent: _buildPaymentsTab(context),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (_isCustomer) {
      final totalSales = contactProvider.getTotalSales();
      final totalPayments = contactProvider.getTotalPayments();
      return ContactHeaderStatsRowWidget(
        title1Key: 'totalSales',
        value1: totalSales,
        color1: colorScheme.primary,
        title2Key: 'totalPayments',
        value2: totalPayments,
        color2: Colors.green,
      );
    } else {
      final totalPurchases = contactProvider.getTotalPurchases();
      final totalPayments = contactProvider.getTotalPayments();
      return ContactHeaderStatsRowWidget(
        title1Key: 'totalPurchases',
        value1: totalPurchases,
        color1: colorScheme.primary,
        title2Key: 'totalPayments',
        value2: totalPayments,
        color2: Colors.green,
      );
    }
  }

  Future<List<dynamic>> _fetchAndMergeTransactions(
      BuildContext context, String contactId) async {
    final provider = context.read<ContactProvider>();
    return provider.getMergedTransactions(contactId);
  }

  Widget _buildTransactionsTab(BuildContext context) {
    final theme = Theme.of(context);

    return FutureBuilder(
      future: _fetchAndMergeTransactions(context, contact.id.toString()),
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
                  onPressed: () => {},
                  child: Text('retry'.tr()),
                ),
              ],
            ),
          );
        }

        final transactions = snapshot.data ?? [];

        if (transactions.isEmpty) {
          if (_isCustomer) {
            return _buildEmptyState(
              context,
              icon: Icons.receipt_long,
              title: 'noTransactionsYet'.tr(),
              message: 'noCustomerTransactionsAddedYet'.tr(),
              buttonText: 'addTransaction'.tr(),
              buttonIcon: Icons.add_shopping_cart,
              onButtonPressed: onAddCustomerOrder ?? () {},
            );
          } else {
            return _buildEmptyState(
              context,
              icon: Icons.receipt_long_outlined,
              title: 'noPurchasesFound'.tr(),
              message: 'noVendorPurchasesAddedYet'.tr(),
              buttonText: 'addPurchaseInvoice'.tr(),
              buttonIcon: Icons.add_shopping_cart,
              onButtonPressed: onAddPurchase ?? () {},
            );
          }
        }

        return TransactionsTableWidget(transactions: transactions);
      },
    );
  }

  Widget _buildPaymentsTab(BuildContext context) {
    final isLoading = _isCustomer
        ? contactProvider.isLoadingPayments
        : contactProvider.isLoadingVendorPayments;

    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    final payments = contactProvider.payments;

    if (payments.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.payments,
        title: 'noPayments'.tr(),
        message: _isCustomer
            ? 'noCustomerPaymentsAddedYet'.tr()
            : 'noVendorPaymentsAddedYet'.tr(),
        buttonText: 'addPayment'.tr(),
        buttonIcon: Icons.add_circle_outline,
        onButtonPressed: onAddPayment ?? () {},
      );
    }

    return AnimationLimiter(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: PaymentsListWidget(
          payments: payments,
          deletePayment: (payment) async {
            if (onDeletePayment != null) {
              await onDeletePayment!(payment);
            }
          },
        ),
      ),
    );
  }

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
                color: colorScheme.primary.withAlpha(10),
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
