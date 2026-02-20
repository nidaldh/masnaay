import 'package:flutter/material.dart';

// import 'package:flutter/scheduler.dart'; // Removed
// import 'package:mahaly/const/router.dart'; // Removed
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';

// import 'package:mahaly/models/vendor/vendor_payment_model.dart'; // Removed
// import 'package:mahaly/screens/contact/customer_desktop_layout.dart'; // Removed
// import 'package:mahaly/utils/api_client.dart'; // Removed
// import 'package:mahaly/utils/number_formatter.dart'; // Removed
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';

// import 'package:mahaly/widgets/common/payment_list_widget.dart'; // Removed
import 'package:mahaly/widgets/contact/customer_reservations_section.dart';
import 'package:mahaly/widgets/contact/detail/customer_overview_section.dart';
import 'package:mahaly/widgets/contact/detail/customer_payments_section.dart';
import 'package:mahaly/widgets/contact/detail/customer_transactions_section.dart';

/// Desktop layout for customer detail screen
/// Optimized for larger screens with a tabbed layout for details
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
  final Function deletePayment;

  const CustomerDetailDesktopLayout({
    super.key,
    required this.contact,
    required this.contactProvider,
    required this.onRefresh,
    required this.onEditContact,
    required this.onGenerateStatement,
    required this.deletePayment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final store = UserManager.store; // Get store instance
    final orders = contactProvider.orders;
    final bool showReservations = store?.enableReservation == true;
    final int tabCount = showReservations ? 3 : 2;

    return DefaultTabController(
      length: tabCount,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview section using the new widget
            CustomerOverviewSection(
              contact: contact,
              contactProvider: contactProvider,
              onEditContact: onEditContact,
              onGenerateStatement: onGenerateStatement,
            ),

            SizedBox(height: Sizes.height_20),

            // Tab bar for sections
            TabBar(
              labelColor: colorScheme.primary,
              unselectedLabelColor: colorScheme.onSurfaceVariant,
              indicatorColor: colorScheme.primary,
              tabs: [
                const Tab(text: 'المعاملات'),
                const Tab(text: 'المدفوعات'),
                if (showReservations) const Tab(text: 'الحجوزات'),
              ],
            ),

            SizedBox(height: Sizes.height_10),

            // Tab content
            Expanded(
              child: TabBarView(
                children: [
                  // Transactions Tab
                  CustomerTransactionsSection(
                    contact: contact,
                    orders: orders,
                  ),
                  // Payments Tab
                  CustomerPaymentsSection(
                    contact: contact,
                    deletePayment: deletePayment,
                  ),
                  // Conditionally add Reservations Tab
                  if (showReservations) const CustomerReservationsSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} // End of CustomerDetailDesktopLayout class
