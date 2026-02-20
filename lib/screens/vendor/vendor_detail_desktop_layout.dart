import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/utils/contact_statement_service.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/contact/detail/customer_overview_section.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/customer_statement/customer_statement_response.dart';
import 'package:mahaly/widgets/contact/detail/customer_statement_view.dart';
import 'package:mahaly/widgets/vendor/detail/vendor_payments_section.dart';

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

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomerOverviewSection(
            contact: vendor,
            contactProvider: vendorProvider,
            onGenerateStatement: onGenerateStatement,
          ),
          SizedBox(height: Sizes.height_20),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3, // Keep flex for statement view
                  child: FutureBuilder<CustomerStatementResponse>(
                    future: ContactStatementService.fetchContactStatement(
                        vendor.id.toString()), // Use vendor.id
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                  color: theme.colorScheme.primary),
                              SizedBox(height: Sizes.height_16),
                              Text(
                                "loading_transactions".tr(),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.7),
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
                                  "error_occurred_title".tr(),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.red,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: Sizes.height_8),
                                Text(
                                  snapshot.error.toString(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.red.withOpacity(0.8),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final statementResponse = snapshot.data;

                      if (statementResponse == null ||
                          statementResponse.transactions.isEmpty) {
                        // Display an empty state or initial balance if applicable
                        if (statementResponse != null &&
                            statementResponse.summary.initialBalance != 0) {
                          return CustomerStatementView(
                              statementResponse: statementResponse);
                        }
                        // You might want a specific empty state for vendors
                        return Center(
                          child: Text(
                            "no_transactions_found"
                                .tr(), // Or a vendor-specific key
                            style: theme.textTheme.titleMedium?.copyWith(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        );
                      }
                      return CustomerStatementView(
                          statementResponse: statementResponse);
                    },
                  ),
                ),
                SizedBox(width: Sizes.width_20),
                // Add spacing between statement and payments
                Expanded(
                  flex: 2, // Keep flex for payments section
                  child: VendorPaymentsSection(
                    payments: payments,
                    isLoadingPayments: isLoadingPayments,
                    onAddPayment: onAddPayment,
                    onDeletePayment: onDeletePayment,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
