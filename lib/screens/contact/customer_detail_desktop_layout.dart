import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/screens/contact/customer_desktop_layout.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';

/// A dummy TickerProvider for use with TabController when we don't have a StatefulWidget
class _DummyTickerProvider extends TickerProvider {
  const _DummyTickerProvider();

  @override
  Ticker createTicker(TickerCallback onTick) =>
      Ticker(onTick, debugLabel: 'dummy');
}

/// Desktop layout for customer detail screen
/// Optimized for larger screens with a side-by-side layout
class CustomerDetailDesktopLayout extends StatelessWidget {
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

  const CustomerDetailDesktopLayout({
    super.key,
    required this.contact,
    required this.contactProvider,
    required this.onRefresh,
    required this.onEditContact,
    required this.onGenerateStatement,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Using the actual orders from the provider instead of an empty list
    final orders = contactProvider.orders;

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview section with customer info and stats
          _buildCustomerOverview(context),

          SizedBox(height: Sizes.height_20),

          // Main content - split into two columns
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left column - Contact info and balance cards
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildEnhancedContactInfo(context),
                      SizedBox(height: Sizes.height_16),
                      _buildEnhancedBalanceSummary(context),
                    ],
                  ),
                ),

                Expanded(
                  flex: 5,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Orders table section - left side
                      Expanded(
                        flex: 3,
                        child: _buildTransactionsTable(context, orders),
                      ),
                      Expanded(
                        flex: 3,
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

  /// Builds an enhanced customer overview section at the top
  Widget _buildCustomerOverview(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final hasDebt = contact.hasDebit;
    final balanceColor = hasDebt ? Colors.red : Colors.green;
    final badge = hasDebt ? 'مدين' : 'دائن';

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
          // Customer avatar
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
                contact.name.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: hasDebt ? Colors.red : colorScheme.primary,
                ),
              ),
            ),
          ),

          SizedBox(width: Sizes.width_20),

          // Customer basic info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      contact.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.phone,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    SizedBox(width: 4),
                    Text(
                      contact.phone,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Balance badge with quick actions
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            decoration: BoxDecoration(
              color: balanceColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              border: Border.all(color: balanceColor.withOpacity(0.1)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: balanceColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: balanceColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  numberFormatter.format(contact.balance.abs()),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: balanceColor,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: Sizes.width_20),

          // Action buttons
          Row(
            children: [
              _buildActionButton(
                context,
                icon: Icons.edit,
                label: 'تعديل',
                color: Colors.orange,
                onTap: onEditContact,
              ),
              SizedBox(width: 8),
              SizedBox(width: 8),
              _buildActionButton(
                context,
                icon: Icons.description,
                label: 'كشف حساب',
                color: colorScheme.primary,
                onTap: onGenerateStatement,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds an enhanced contact information card
  Widget _buildEnhancedContactInfo(BuildContext context) {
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
                  'معلومات الاتصال',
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
                  title: 'رقم الهاتف',
                  value: contact.phone,
                  // // onTap: () =>
                  //     CustomerDetailSharedWidgets._makePhoneCall(contact.phone),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds an enhanced balance summary card
  Widget _buildEnhancedBalanceSummary(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasDebt = contact.hasDebit;

    // Calculate total sales from contactProvider
    final totalSales = contactProvider.getTotalSales();
    // Get total payments from the provider
    final totalPayments = contactProvider.getTotalPayments();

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
                        'ملخص الحساب',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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
                      'الرصيد الحالي',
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
                          numberFormatter.format(contact.balance.abs()),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: hasDebt ? Colors.red : Colors.green,
                          ),
                        ),
                        SizedBox(width: 4),
                        Text(
                          hasDebt ? '(مدين)' : '(دائن)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: hasDebt ? Colors.red : Colors.green,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: Sizes.height_30),

                    // Stats row
                    Expanded(
                      child: Row(
                        children: [
                          _buildBalanceStatCard(
                            context,
                            title: 'إجمالي المبيعات',
                            value: numberFormatter.format(totalSales),
                            icon: Icons.shopping_cart,
                            color: colorScheme.primary,
                          ),
                          SizedBox(width: Sizes.width_16),
                          _buildBalanceStatCard(
                            context,
                            title: 'إجمالي المدفوعات',
                            value: numberFormatter.format(totalPayments),
                            icon: Icons.payments,
                            color: Colors.green,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: Sizes.height_20),

                    // Progress bar showing debt/payment ratio
                    if (totalSales > 0)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'نسبة المدفوعات للمبيعات',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              Text(
                                _calculatePaymentPercentage(
                                    totalSales, totalPayments),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                          _buildPaymentProgressBar(
                              context, totalSales, totalPayments),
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

  void _sort<T>(int columnIndex, bool ascending, List<ContactModel> contacts) {}

  /// Builds the transactions table with enhanced styling that includes both orders and purchases
  Widget _buildTransactionsTable(
      BuildContext context, List<OrderModel> orders) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final CustomerDesktopLayout customerDesktopLayout = CustomerDesktopLayout(
      searchController: TextEditingController(),
      tabController:
          TabController(length: 3, vsync: const _DummyTickerProvider()),
      onFilterChanged: () {},
      sortAscending: true,
      sortColumnIndex: 0,
      onSort: _sort,
    );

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
              ],
            ),
          ),

          // Table content with orders and purchases
          Expanded(
            child: customerDesktopLayout.buildCustomerTransactionsTable(
                context, contact.id.toString()),
          ),
        ],
      ),
    );
  }

  /// Builds an action button with icon and label
  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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

  /// Build a balance stat card with improved styling
  Widget _buildBalanceStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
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
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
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
      BuildContext context, num totalSales, num totalPayments) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Calculate percentage
    double percentage = 0;
    if (totalSales > 0) {
      percentage = (totalPayments / totalSales) * 100;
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

  /// Calculate payment to sales percentage
  String _calculatePaymentPercentage(num totalSales, num totalPayments) {
    if (totalSales <= 0) {
      return '0%';
    }

    final percentage = (totalPayments / totalSales) * 100;
    return '${percentage.toStringAsFixed(1)}%';
  }

  /// Builds the payments section
  Widget _buildPaymentsSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final payments = contactProvider.payments;
    final isLoading = contactProvider.isLoadingPayments;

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
                      'المدفوعات',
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
                  onPressed: () => router.push('/add-contact-payment', extra: {
                    'contact': contact,
                  }),
                  icon: Icon(Icons.add, size: 18),
                  label: Text('إضافة دفعة'),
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
            child: isLoading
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
            'لا توجد مدفوعات مسجلة',
            style: theme.textTheme.titleSmall,
          ),
          SizedBox(height: 8),
          Text(
            'أضف دفعة جديدة لتسجيل المدفوعات',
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
        deletePayment: (payment) async {
          try {
            await ApiClient.delete(
                '/api/v1/contacts/${contact.id}/payment/${payment.id}');
            contactProvider.getContactPayments(contact.id);
            contactProvider.fetchContactDetails(contact.id);
          } catch (e, s) {
            ApiClient.logError(e, s);
          }
        },
      ),
    );
  }
}
