import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/screens/contact/contact_detail_base_mobile_layout.dart';
import 'package:mahaly/screens/contact/customer_detail_shared_widgets.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';
import 'package:mahaly/widgets/common/transactions_table_widget.dart'; // Import the new widget
import 'package:provider/provider.dart';
import 'package:mahaly/screens/contact/customer_desktop_layout.dart'; // Added import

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
      headerDetails: _buildCustomerHeaderDetails(context),
      actionButtons: _buildCustomerActionButtons(context),
      transactionsTabContent: _buildTransactionsTab(context),
      paymentsTabContent: _buildPaymentsTab(context),
      informationTabContent: _buildInformationTab(context),
    );
  }

  /// Builds the customer-specific header details (Total Sales and Total Payments)
  Widget _buildCustomerHeaderDetails(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalSales = contactProvider.getTotalSales();
    final totalPayments = contactProvider.getTotalPayments();

    return Row(
      children: [
        _buildMiniStatCard(
          context,
          title: 'إجمالي المبيعات',
          value: numberFormatter.format(totalSales),
          icon: Icons.shopping_cart,
          color: colorScheme.primary,
        ),
        SizedBox(width: Sizes.width_12),
        _buildMiniStatCard(
          context,
          title: 'إجمالي المدفوعات',
          value: numberFormatter.format(totalPayments),
          icon: Icons.payments,
          color: Colors.green,
        ),
      ],
    );
  }

  /// Builds the customer-specific action buttons
  List<Widget> _buildCustomerActionButtons(BuildContext context) {
    return [
      _buildActionButton(
        context,
        icon: Icons.edit,
        label: 'تعديل',
        color: Colors.orange,
        onTap: onEditContact,
      ),
      _buildActionButton(
        context,
        icon: Icons.payments,
        label: 'إضافة دفعة',
        color: Colors.green,
        onTap: () =>
            router.push('/add-contact-payment', extra: {'contact': contact}),
      ),
      _buildActionButton(
        context,
        icon: Icons.description,
        label: 'كشف حساب',
        color: Colors.blue,
        onTap: onGenerateStatement,
      ),
    ];
  }

  /// Builds the transactions tab content for customers
  Widget _buildTransactionsTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Create an instance of CustomerDesktopLayout to use its methods
    final CustomerDesktopLayout customerDesktopLayout = CustomerDesktopLayout(
      searchController: TextEditingController(),
      tabController: TabController(
          length: 3, vsync: Navigator.of(context)), // Use Navigator for vsync
      onFilterChanged: () {},
      sortAscending: true,
      sortColumnIndex: 0,
      onSort:
          <T>(int columnIndex, bool ascending, List<ContactModel> contacts) {
        // This is just a placeholder since we're not using sorting functionality
        // in the mobile transactions tab
      },
    );

    return FutureBuilder(
      future: customerDesktopLayout.fetchAndMergeTransactions(
          context, contact.id.toString()),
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
                  'حدث خطأ أثناء تحميل المعاملات',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.red,
                  ),
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => {}, // No setState in StatelessWidget
                  child: Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }

        final transactions =
            (snapshot.data as List<dynamic>?) ?? []; // Cast snapshot.data

        if (transactions.isEmpty) {
          return _buildEmptyState(
            context,
            icon: Icons.receipt_long,
            title: 'لا توجد معاملات',
            message: 'لم يتم إضافة أي معاملات لهذا الزبون بعد',
            buttonText: 'إضافة معاملة',
            buttonIcon: Icons.add_shopping_cart,
            onButtonPressed: () => router.push('/order-form', extra: contact),
          );
        }

        return TransactionsTableWidget(
            transactions: transactions); // Now correctly typed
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
        title: 'لا توجد مدفوعات',
        message: 'لم يتم إضافة أي مدفوعات لهذا الزبون بعد',
        buttonText: 'إضافة دفعة',
        buttonIcon: Icons.add_circle_outline,
        onButtonPressed: () =>
            router.push('/add-contact-payment', extra: {'contact': contact}),
      );
    }

    return AnimationLimiter(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: PaymentsListWidget(
          payments: payments,
          deletePayment: (payment) async {
            // Since this is a StatelessWidget, we cannot use setState.
            // The state management should be handled by the provider or parent widget.
            // For now, we'll just call the provider methods directly.
            try {
              await ApiClient.delete(
                  '/api/v1/contacts/${contact.id}/payment/${payment.id}');
              await contactProvider.getContactPayments(contact.id);
              await contactProvider.fetchContactDetails(contact.id);
            } catch (e, s) {
              ApiClient.logError(e, s);
            }
          },
        ),
      ),
    );
  }

  /// Builds the information tab content for customers
  Widget _buildInformationTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
                        'معلومات الاتصال',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: Sizes.height_30),
                  if (contact.phone.isNotEmpty)
                    _buildContactInfoItem(
                      context,
                      icon: Icons.phone,
                      title: 'رقم الهاتف',
                      value: contact.phone,
                      onTap: () {},
                    ),

                  // Add more contact info items as needed
                ],
              ),
            ),
          ),

          SizedBox(height: Sizes.height_16),

          // Additional information can be added here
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
                      Icon(Icons.history, color: colorScheme.primary),
                      SizedBox(width: Sizes.width_10),
                      Text(
                        'نشاط الحساب',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: Sizes.height_30),

                  // Account activity information could go here
                  Center(
                    child: Text(
                      'سيتم عرض نشاط الحساب هنا',
                      style: theme.textTheme.bodyMedium,
                    ),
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

  /// Builds a mini stat card for balance summary
  Widget _buildMiniStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 14),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2),
                  Text(
                    value,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds an action button
  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w500,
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

  /// Get color for progress bar based on percentage
  Color _getProgressColor(double percentage) {
    if (percentage < 30) {
      return Colors.red;
    } else if (percentage < 70) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }
}
