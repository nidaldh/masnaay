import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/main.dart'; // Import for navigatorKey
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/screens/contact/contact_detail_base_mobile_layout.dart'; // Import the base layout
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';
import 'package:mahaly/widgets/common/transactions_table_widget.dart'; // Import the new widget
import 'package:mahaly/widgets/contact/detail/contact_header_stats_row_widget.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

/// Mobile layout for vendor detail screen
/// Optimized for smaller screens with a vertical scrolling layout
class VendorDetailMobileLayout extends StatelessWidget {
  /// The vendor being displayed
  final ContactModel vendor;

  /// The list of purchases for this vendor
  final List<PurchaseModel> purchases;

  /// The list of payments for this vendor
  final List<PaymentModel> payments;

  /// Whether payments are being loaded
  final bool isLoadingPayments;

  /// The vendor provider for data
  final ContactProvider vendorProvider;

  /// Callback for editing the vendor
  final VoidCallback onEditVendor;

  /// Callback for adding a purchase
  final VoidCallback onAddPurchase;

  /// Callback for adding a payment
  final VoidCallback onAddPayment;

  /// Callback for viewing payments
  final VoidCallback onViewPayments;

  /// Callback for viewing purchase details
  final Function(PurchaseModel) onViewPurchase;

  /// Callback to delete a payment
  final Function(PaymentModel) onDeletePayment;

  const VendorDetailMobileLayout({
    super.key,
    required this.vendor,
    required this.purchases,
    required this.payments,
    required this.isLoadingPayments,
    required this.vendorProvider,
    required this.onEditVendor,
    required this.onAddPurchase,
    required this.onAddPayment,
    required this.onViewPayments,
    required this.onViewPurchase,
    required this.onDeletePayment,
  });

  @override
  Widget build(BuildContext context) {
    return ContactDetailBaseMobileLayout(
      contact: vendor,
      onRefresh: () async {
        // Assuming vendorProvider handles refreshing both purchases and payments
        await vendorProvider.fetchPurchases(vendor.id);
        await vendorProvider.fetchVendorPayments(vendor.id);
      },
      headerDetails: _buildVendorHeader(context),
      transactionsTabContent: _buildTransactionsTab(context),
      paymentsTabContent: _buildPaymentsTab(context),
    );
  }

  /// Builds the vendor-specific header using ContactHeaderStatsRowWidget
  Widget _buildVendorHeader(BuildContext context) {
    final totalPurchases = vendorProvider.getTotalPurchases();
    final totalPayments = vendorProvider.getTotalPayments();
    final colorScheme = Theme.of(context).colorScheme;

    return ContactHeaderStatsRowWidget(
      title1Key: 'total_purchases',
      value1: totalPurchases,
      color1: colorScheme.primary,
      title2Key: 'total_payments',
      value2: totalPayments,
      color2: Colors.green, // Or colorScheme.secondary, adjust as needed
    );
  }

  /// Builds the transactions tab content for vendors
  Widget _buildTransactionsTab(BuildContext context) {
    final theme = Theme.of(context);
    final mergedTransactions = _getMergedTransactions();

    if (mergedTransactions.isEmpty) {
      return _buildEmptyState(
        context: context,
        title: 'noPurchasesFound'.tr(),
        message: 'noVendorPurchasesAddedYet'.tr(),
        buttonText: 'addPurchaseInvoice'.tr(),
        icon: Icons.receipt_long_outlined,
        onButtonPressed: onAddPurchase,
      );
    }
    return TransactionsTableWidget(transactions: mergedTransactions);
  }

  /// Merges orders and purchases into a single list of transactions
  List<dynamic> _getMergedTransactions() {
    // Create a combined list of transactions (both orders and purchases)
    final allTransactions = <dynamic>[...purchases];

    // Add orders to the transactions list if available
    if (vendorProvider.orders.isNotEmpty) {
      allTransactions.addAll(vendorProvider.orders);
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
        dateA = DateTime.now(); // Fallback
      }

      if (b is OrderModel) {
        dateB = b.date;
      } else if (b is PurchaseModel) {
        dateB = DateTime.parse(b.date);
      } else {
        dateB = DateTime.now(); // Fallback
      }

      return dateB.compareTo(dateA); // Descending order (newest first)
    });

    return allTransactions;
  }

  /// Builds the payments tab content
  Widget _buildPaymentsTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (isLoadingPayments) {
      return Center(child: CircularProgressIndicator());
    }

    if (payments.isEmpty) {
      return _buildEmptyState(
        context: context,
        title: 'no_payments'.tr(),
        message: 'noVendorPaymentsAddedYet'.tr(),
        buttonText: 'add_payment'.tr(),
        icon: Icons.payment_outlined,
        onButtonPressed: onAddPayment,
      );
    }

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      child: PaymentsListWidget(
        payments: payments,
        deletePayment: onDeletePayment,
      ),
    );
  }

  /// Builds an empty state for tabs
  Widget _buildEmptyState({
    required BuildContext context,
    required String title,
    required String message,
    required String buttonText,
    required IconData icon,
    required VoidCallback onButtonPressed,
  }) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: Sizes.iconSize_50,
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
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
              icon: Icon(Icons.add),
              label: Text(buttonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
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

  /// Builds a mini stat card
  Widget _buildMiniStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
    required TextStyle? textStyle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: textStyle?.copyWith(
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: Sizes.height_4),
        Text(
          value,
          style: textStyle?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
