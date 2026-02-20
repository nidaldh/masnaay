import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/customer_statement/customer_statement_response.dart';
import 'package:mahaly/utils/contact_statement_service.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/contact/detail/customer_statement_view.dart';

class CustomerTransactionsSection extends StatelessWidget {
  final ContactModel contact;

  const CustomerTransactionsSection({
    super.key,
    required this.contact,
  });

  @override
  Widget build(BuildContext context) {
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
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Table header with improved styling and semantics
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_20,
              vertical: Sizes.paddingAll_16,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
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
                      "transactions_list".tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Table content using CustomerStatementView
          Expanded(
            child: buildCustomerStatement(
              context,
              contact.id.toString(),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the customer statement view
  Widget buildCustomerStatement(BuildContext context, String contactId) {
    final theme = Theme.of(context);

    return FutureBuilder<CustomerStatementResponse>(
      future: ContactStatementService.fetchContactStatement(contactId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: theme.colorScheme.primary),
                SizedBox(height: Sizes.height_16),
                Text(
                  "loading_transactions".tr(),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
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
          if (statementResponse != null &&
              statementResponse.summary.initialBalance != 0) {
            return CustomerStatementView(statementResponse: statementResponse);
          }
          return _buildEmptyTransactionsState(context);
        }

        return CustomerStatementView(statementResponse: statementResponse);
      },
    );
  }

  Widget _buildEmptyTransactionsState(BuildContext context) {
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
                color: colorScheme.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long,
                size: Sizes.iconSize_60,
                color: colorScheme.primary.withOpacity(0.7),
              ),
            ),
            SizedBox(height: Sizes.height_20),
            Text(
              "no_transactions".tr(),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            SizedBox(height: Sizes.height_10),
            Text(
              'لا توجد حركات لعرضها في كشف الحساب.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
