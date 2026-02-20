import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/screens/contact/detail/widgets/customer_detail_desktop_widget.dart';
import 'package:mahaly/screens/contact/detail/widgets/customer_overview_section.dart';
import 'package:mahaly/utils/contact_statement_service.dart';
import 'package:mahaly/models/customer_statement/customer_statement_response.dart';
import 'package:mahaly/widgets/contact/detail/customer_statement_view.dart';
import 'package:mahaly/widgets/vendor/detail/vendor_payments_section.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

/// Unified desktop layout that delegates to customer or vendor implementations
class ContactDetailDesktopLayout extends StatelessWidget {
  final ContactModel contact;
  final ContactProvider contactProvider;

  final Future<void> Function() onEditContact;
  final Future<void> Function() onGenerateStatement;

  // Vendor-only callbacks
  final VoidCallback? onAddPayment;
  final Function(PaymentModel) onDeletePayment;

  const ContactDetailDesktopLayout({
    super.key,
    required this.contact,
    required this.contactProvider,
    required this.onEditContact,
    required this.onGenerateStatement,
    required this.onDeletePayment,
    this.onAddPayment,
  });

  bool get _isCustomer => contact.type == ContactType.customer;

  @override
  Widget build(BuildContext context) {
    if (_isCustomer) {
      return CustomerDetailDesktopWidget(
        contact: contact,
        contactProvider: contactProvider,
        onEditContact: onEditContact,
        onGenerateStatement: onGenerateStatement,
        deletePayment: onDeletePayment,
      );
    }

    return _buildVendorDesktopLayout(context);
  }

  Widget _buildVendorDesktopLayout(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview section using the customer overview widget
          CustomerOverviewSection(
            contact: contact,
            contactProvider: contactProvider,
            onGenerateStatement: onGenerateStatement,
          ),
          SizedBox(height: Sizes.height_20),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: FutureBuilder<CustomerStatementResponse>(
                    future: ContactStatementService.fetchContactStatement(
                        contact.id.toString()),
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
                                "loadingTransactions".tr(),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color:
                                      theme.colorScheme.onSurface.withAlpha(70),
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
                                  "errorOccurredTitle".tr(),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.red,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: Sizes.height_8),
                                Text(
                                  snapshot.error.toString(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.red.withAlpha(8),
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
                        if (statementResponse != null &&
                            statementResponse.summary.initialBalance != 0) {
                          return CustomerStatementView(
                              statementResponse: statementResponse);
                        }
                        return Center(
                          child: Text(
                            "noTransactionsFound".tr(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withAlpha(70),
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
                Expanded(
                  flex: 2,
                  child: VendorPaymentsSection(
                    payments: contactProvider.payments,
                    isLoadingPayments: contactProvider.isLoadingVendorPayments,
                    onAddPayment: onAddPayment ?? () {},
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
