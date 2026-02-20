import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';

import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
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
  final Function(PaymentModel) deletePayment;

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
                Tab(text: 'transactions_list'.tr()),
                Tab(text: 'payments'.tr()),
                if (showReservations) Tab(text: 'reservations'.tr()),
              ],
            ),

            SizedBox(height: Sizes.height_10),

            // Tab content
            Expanded(
              child: TabBarView(
                children: [
                  CustomerTransactionsSection(
                    contact: contact,
                    // orders: orders,
                  ),
                  CustomerPaymentsSection(
                    contact: contact,
                    deletePayment: deletePayment,
                  ),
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
