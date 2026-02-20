import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';
import 'package:mahaly/widgets/common/transactions_table_widget.dart';
import 'package:mahaly/widgets/contact/detail/customer_overview_section.dart';
import 'package:mahaly/widgets/statement/statement_export_dialog.dart';
import 'package:easy_localization/easy_localization.dart';

/// Desktop layout for vendor detail screen
/// Optimized for larger screens with side-by-side layout
class VendorDetailDesktopLayout extends StatelessWidget {
  /// The vendor being displayed
  final ContactModel vendor;

  /// The list of purchases for this vendor
  final List<PurchaseModel> purchases;

  /// The list of payments for this vendor
  final List<PaymentModel> payments;

  /// Whether payments are being loaded
  final bool isLoadingPayments;

  /// The vendor provider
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

  /// Callback to generate a statement
  final VoidCallback onGenerateStatement;

  /// Sort column index for DataTable
  final int? sortColumnIndex;

  /// Sort ascending flag for DataTable
  final bool sortAscending;

  /// Sort callback for DataTable
  final Function(int, bool)? onSort;

  /// VendorDetailDesktopLayout constructor with statement generation callback
  const VendorDetailDesktopLayout({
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
    required this.onGenerateStatement,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vendor overview section
          CustomerOverviewSection(
            contact: vendor,
            contactProvider: vendorProvider,
            onGenerateStatement: onGenerateStatement,
          ),

          SizedBox(height: Sizes.height_20),

          // Main content area
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Right section with purchases and payments
                Expanded(
                  flex: 5,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildTransactionsCard(theme, context),
                      ),
                      Expanded(
                        flex: 2,
                        child: _buildPaymentsSection(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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

    return allTransactions;
  }

  /// Builds an enhanced vendor overview section at the top
  Widget _buildVendorOverview(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final hasDebt = vendor.hasDebit;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Vendor avatar
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: hasDebt
                    ? Colors.red.withOpacity(0.3)
                    : colorScheme.primary.withOpacity(0.3),
                width: 3,
              ),
            ),
            child: CircleAvatar(
              radius: 40,
              backgroundColor: hasDebt
                  ? Colors.red.withOpacity(0.1)
                  : colorScheme.primary.withOpacity(0.1),
              child: Text(
                vendor.name.substring(0, 1).toUpperCase(),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: hasDebt ? Colors.red : colorScheme.primary,
                ),
              ),
            ),
          ),

          SizedBox(width: Sizes.width_20),

          // Vendor basic info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      vendor.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                if (vendor.phone.isNotEmpty == true)
                  Row(
                    children: [
                      Icon(
                        Icons.phone,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(width: 4),
                      Text(
                        vendor.phone,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // Action buttons
          Row(
            children: _buildVendorActionButtons(context),
          ),
        ],
      ),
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

  // ----------------------------------
  // VENDOR INFO CARD
  // ----------------------------------
  Widget _buildVendorInfoCard(ThemeData theme, BuildContext context) {
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_20,
              vertical: Sizes.paddingAll_16,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface,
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
          ),

          // Card content
          Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildContactInfoItem(
                  context,
                  icon: Icons.phone,
                  title: 'phone_number'.tr(),
                  value: vendor.phone,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a contact info item with optional action
  Widget _buildContactInfoItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    bool isMultiline = false,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isClickable = onTap != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: colorScheme.primary,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    value,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: isClickable ? colorScheme.primary : null,
                      decoration: isClickable ? TextDecoration.underline : null,
                    ),
                    overflow: isMultiline ? null : TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isClickable)
              Icon(
                Icons.open_in_new,
                size: 16,
                color: colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  /// Builds an enhanced balance summary card
  Widget _buildEnhancedBalanceSummary(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasDebt = vendor.hasCredit;

    // Calculate totals
    final totalPurchases = vendorProvider.getTotalPurchases();
    final totalPayments = vendorProvider.getTotalPayments();

    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card header
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingAll_20,
                vertical: Sizes.paddingAll_16,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surface,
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
                      Icon(
                        Icons.account_balance_wallet,
                        color: colorScheme.primary,
                      ),
                      SizedBox(width: Sizes.width_10),
                      Text(
                        'account_summary'.tr(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showVendorStatementDialog(context),
                    icon: Icon(Icons.description, size: 18),
                    label: Text('statement'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              ),
            ),
            // Card content
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Current balance section
                    Text(
                      'current_balance'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          numberFormatter.format(vendor.balance.abs()),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: hasDebt ? Colors.red : Colors.green,
                          ),
                        ),
                        SizedBox(width: 4),
                        Text(
                          hasDebt ? 'debit'.tr() : 'credit'.tr(),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: hasDebt ? Colors.red : Colors.green,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: Sizes.height_30),

                    // Stats row
                    Expanded(
                      child: _buildVendorHeaderDetails(context),
                    ),

                    SizedBox(height: Sizes.height_20),

                    // Progress bar showing debt/payment ratio
                    if (totalPurchases > 0)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'payment_ratio'.tr(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              Text(
                                _calculatePaymentPercentage(
                                    totalPurchases, totalPayments),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                          _buildPaymentProgressBar(
                              context, totalPurchases, totalPayments),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the vendor header details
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

  /// Build a balance stat card with improved styling
  Widget _buildMiniStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
    required TextStyle? textStyle,
  }) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: textStyle?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a progress bar for payment percentage
  Widget _buildPaymentProgressBar(
      BuildContext context, num totalPurchases, num totalPayments) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Calculate percentage
    double percentage = 0;
    if (totalPurchases > 0) {
      percentage = (totalPayments / totalPurchases) * 100;
    }

    percentage = percentage.clamp(0, 100);

    // Determine color based on percentage
    Color progressColor;
    if (percentage < 30) {
      progressColor = Colors.red;
    } else if (percentage < 70) {
      progressColor = Colors.orange;
    } else {
      progressColor = Colors.green;
    }

    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        children: [
          Container(
            width: (percentage / 100) *
                (MediaQuery.of(context).size.width * 0.25 - 40),
            decoration: BoxDecoration(
              color: progressColor,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      ),
    );
  }

  /// Calculate payment to purchases percentage
  String _calculatePaymentPercentage(num totalPurchases, num totalPayments) {
    if (totalPurchases <= 0) {
      return '0%';
    }

    final percentage = (totalPayments / totalPurchases) * 100;
    return '${percentage.toStringAsFixed(1)}%';
  }

  // ----------------------------------
  // TRANSACTIONS CARD
  // ----------------------------------
  /// Builds the transactions card showing all vendor transactions
  Widget _buildTransactionsCard(ThemeData theme, BuildContext context) {
    final mergedTransactions = _getMergedTransactions();

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Table header
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_20,
              vertical: Sizes.paddingAll_16,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Sizes.radius_12),
                topRight: Radius.circular(Sizes.radius_12),
              ),
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withOpacity(0.1),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.receipt_long, color: theme.colorScheme.primary),
                    SizedBox(width: Sizes.width_10),
                    Text(
                      'transactions'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${mergedTransactions.length}',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                // Add new purchase button
                ElevatedButton.icon(
                  onPressed: onAddPurchase,
                  icon: Icon(Icons.add, size: 18),
                  label: Text('add_purchase'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),

          // Table content
          Expanded(
            child: mergedTransactions.isEmpty
                ? _buildEmptyPurchasesState(context)
                : TransactionsTableWidget(transactions: mergedTransactions),
          ),
        ],
      ),
    );
  }

  /// Builds an empty state for purchases
  Widget _buildEmptyPurchasesState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              color: colorScheme.primary,
              size: 40,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'no_purchases'.tr(),
            style: theme.textTheme.titleSmall,
          ),
          SizedBox(height: 8),
          Text(
            'add_new_purchases'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the payments section
  Widget _buildPaymentsSection(BuildContext context) {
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
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_20,
              vertical: Sizes.paddingAll_16,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface,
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
                    Icon(Icons.payments, color: colorScheme.primary),
                    SizedBox(width: Sizes.width_10),
                    Text(
                      'payments'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 12),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${payments.length}',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                // Add payment button
                ElevatedButton.icon(
                  onPressed: onAddPayment,
                  icon: Icon(Icons.add, size: 18),
                  label: Text('add_payment'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingPayments
                ? Center(child: CircularProgressIndicator())
                : payments.isEmpty
                    ? _buildEmptyPaymentsState(context)
                    : _buildPaymentsContent(context, payments),
          ),
        ],
      ),
    );
  }

  /// Builds an empty state for payments
  Widget _buildEmptyPaymentsState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.payments_outlined,
              color: Colors.green,
              size: 40,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'no_payments'.tr(),
            style: theme.textTheme.titleSmall,
          ),
          SizedBox(height: 8),
          Text(
            'add_new_payments'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the payments list content
  Widget _buildPaymentsContent(
      BuildContext context, List<PaymentModel> payments) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      child: PaymentsListWidget(
        payments: payments,
        deletePayment: onDeletePayment,
      ),
    );
  }

  /// Builds an action button with icon and label
  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required TextStyle? textStyle,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: textStyle,
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
      ),
    );
  }

  /// Shows statement export dialog for the vendor
  void _showVendorStatementDialog(BuildContext context) {
    StatementExporter.showExportDialog(
      context,
      contactId: vendor.id,
      contactName: vendor.name,
      isVendor: true,
    );
  }
}
