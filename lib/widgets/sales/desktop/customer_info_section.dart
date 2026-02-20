import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart'; // Import ContactModel for ContactType
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';

/// Component for customer selection and credit usage
class CustomerInfoSection extends StatelessWidget {
  final SalesProvider provider;
  final VoidCallback onCustomerSelected;

  const CustomerInfoSection({
    super.key,
    required this.provider,
    required this.onCustomerSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.requiredAmount <= 0 ||
        !(UserManager.store?.enableCustomers == true)) {
      return SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.height_16),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: OrderSummaryUtils.getSectionDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderSummaryUtils.buildSectionHeader(
              context, 'بيانات الزبون', Icons.person_outline),
          SizedBox(height: Sizes.height_12),

          // Customer autocomplete field
          ContactAutocomplete(
            // Pass the required parameters
            contactTypeToAdd: ContactType.customer, // Specify type to add
            selectedContact: provider
                .selectedContact, // Pass selected contact from SalesProvider
            onContactSelected: (contact) {
              provider.setSelectedContact(contact); // Update SalesProvider
              onCustomerSelected(); // Call original callback
            },
          ),

          // Credit usage notification (when customer has credit)
          if (provider.selectedContact != null && provider.contactCredit > 0)
            _buildCreditUsageNotification(context),
        ],
      ),
    );
  }

  Widget _buildCreditUsageNotification(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(top: Sizes.height_12),
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.account_balance_wallet,
            color: Colors.green,
            size: Sizes.iconSize_20,
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'استخدام رصيد العميل',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'تم استخدام ${numberFormatter.format(provider.contactCredit)} من رصيد العميل في هذه الفاتورة',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
