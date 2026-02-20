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
      headerDetails: _buildVendorHeaderDetails(context),
      actionButtons: _buildVendorActionButtons(context),
      transactionsTabContent: _buildTransactionsTab(context),
      paymentsTabContent: _buildPaymentsTab(context),
      informationTabContent: _buildInformationTab(context),
    );
  }

  /// Builds the vendor-specific header details (Total Purchases and Total Payments)
  Widget _buildVendorHeaderDetails(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalPurchases = vendorProvider.getTotalPurchases();
    final totalPayments = vendorProvider.getTotalPayments();
    final textTheme = theme.textTheme;

    return Row(
      children: [
        _buildMiniStatCard(
          context,
          title: 'total_purchases'.tr(),
          value: numberFormatter.format(totalPurchases),
          color: colorScheme.primary,
          textStyle: textTheme.bodyMedium,
        ),
        SizedBox(width: Sizes.width_12),
        _buildMiniStatCard(
          context,
          title: 'total_payments'.tr(),
          value: numberFormatter.format(totalPayments),
          color: Colors.green,
          textStyle: textTheme.bodyMedium,
        ),
      ],
    );
  }

  /// Builds the vendor-specific action buttons
  List<Widget> _buildVendorActionButtons(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return [
      _buildActionButton(
        context,
        icon: Icons.edit,
        label: 'edit'.tr(),
        color: Colors.orange,
        textStyle: textTheme.labelLarge,
        onTap: onEditVendor,
      ),
      _buildActionButton(
        context,
        icon: Icons.shopping_cart_outlined,
        label: 'add_purchase'.tr(),
        color: colorScheme.primary,
        textStyle: textTheme.labelLarge,
        onTap: onAddPurchase,
      ),
      _buildActionButton(
        context,
        icon: Icons.payments,
        label: 'add_payment'.tr(),
        color: Colors.green,
        textStyle: textTheme.labelLarge,
        onTap: onAddPayment,
      ),
      _buildActionButton(
        context,
        icon: Icons.list_alt,
        label: 'view_payments'.tr(),
        color: colorScheme.secondary,
        textStyle: textTheme.labelLarge,
        onTap: onViewPayments,
      ),
    ];
  }

  /// Builds the transactions tab content for vendors
  Widget _buildTransactionsTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Get merged transactions from the vendor provider
    List<dynamic> transactions = _getMergedTransactions();

    if (transactions.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.receipt_long,
        title: 'no_transactions'.tr(),
        message: 'no_transactions_message'.tr(),
        buttonText: 'add_purchase'.tr(),
        buttonIcon: Icons.add_shopping_cart,
        onButtonPressed: onAddPurchase,
      );
    }

    // Use the reusable TransactionsTableWidget
    return TransactionsTableWidget(transactions: transactions);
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
        context,
        icon: Icons.payments,
        title: 'no_payments'.tr(),
        message: 'no_payments_message'.tr(),
        buttonText: 'add_payment'.tr(),
        buttonIcon: Icons.add_circle_outline,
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

  /// Builds the information tab content
  Widget _buildInformationTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final vendor = this.vendor; // Use this.vendor to access the widget property

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Contact information card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, color: colorScheme.primary),
                      SizedBox(width: Sizes.width_10),
                      Text(
                        'vendor_info'.tr(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: Sizes.height_30),
                  if (vendor.phone.isNotEmpty)
                    _buildContactInfoItem(
                      context,
                      icon: Icons.phone,
                      title: 'phone_number'.tr(),
                      value: vendor.phone,
                      onTap: () {},
                    ),

                  // Add more contact info items as needed
                ],
              ),
            ),
          ),

          SizedBox(height: Sizes.height_16),

          // Transactions summary card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.assessment, color: colorScheme.primary),
                      SizedBox(width: Sizes.width_10),
                      Text(
                        'transactions_summary'.tr(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: Sizes.height_30),
                  _buildInfoStat(
                    context,
                    title: 'purchase_count'.tr(),
                    value: '${purchases.length}',
                    icon: Icons.shopping_cart,
                    color: colorScheme.primary,
                  ),
                  SizedBox(height: Sizes.height_12),
                  _buildInfoStat(
                    context,
                    title: 'payment_count'.tr(),
                    value: '${payments.length}',
                    icon: Icons.payments,
                    color: Colors.green,
                  ),
                  SizedBox(height: Sizes.height_12),
                  _buildInfoStat(
                    context,
                    title: 'current_debt'.tr(),
                    value: numberFormatter.format(vendor.balance.abs()),
                    icon: Icons.account_balance_wallet,
                    color: vendor.hasDebit ? Colors.red : Colors.green,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a contact information item
  Widget _buildContactInfoItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final isClickable = onTap != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 20,
              color: theme.colorScheme.primary.withOpacity(0.7),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    value,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: isClickable ? theme.colorScheme.primary : null,
                      decoration: isClickable ? TextDecoration.underline : null,
                    ),
                  ),
                ],
              ),
            ),
            if (isClickable)
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: theme.colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  /// Builds an info stat item for the information tab
  Widget _buildInfoStat(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 18,
            color: color,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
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

  /// Builds a mini stat card
  Widget _buildMiniStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
    required TextStyle? textStyle,
  }) {
    return Expanded(
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
          ),
        ],
      ),
    );
  }

  /// Builds an action button
  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required TextStyle? textStyle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            label,
            style: textStyle?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
