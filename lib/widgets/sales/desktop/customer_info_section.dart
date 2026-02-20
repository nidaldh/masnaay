import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart'; // Import ContactModel for ContactType
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';
import 'package:easy_localization/easy_localization.dart';

/// Component for customer selection and credit usage
class CustomerInfoSection extends StatelessWidget {
  final SalesProvider provider;
  final VoidCallback onCustomerSelected;
  final dynamic orderId;

  const CustomerInfoSection({
    super.key,
    required this.provider,
    required this.onCustomerSelected,
    this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    if (UserManager.store?.enableCustomers == false) {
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

          // Show contact info differently based on edit mode
          if (orderId != null)
            _buildReadOnlyContactInfo(context)
          else
            _buildEditableContactInfo(context),

          // Credit usage notification (when customer has credit)
          if (provider.selectedContact != null && provider.contactCredit > 0)
            _buildCreditUsageNotification(context),
        ],
      ),
    );
  }

  Widget _buildReadOnlyContactInfo(BuildContext context) {
    final theme = Theme.of(context);
    final contact = provider.selectedContact;

    if (contact == null) {
      return Container(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          border: Border.all(color: theme.colorScheme.outline.withAlpha(50)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.person_off,
              color: theme.colorScheme.onSurfaceVariant,
              size: Sizes.iconSize_20,
            ),
            SizedBox(width: Sizes.width_12),
            Text(
              "noContactAssigned".tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: theme.colorScheme.outline.withAlpha(50)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.person,
            color: theme.colorScheme.primary,
            size: Sizes.iconSize_20,
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (contact.phone.isNotEmpty)
                  Text(
                    contact.phone,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_8,
              vertical: Sizes.paddingAll_4,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(Sizes.radius_4),
            ),
            child: Text(
              "readOnly".tr(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableContactInfo(BuildContext context) {
    return ContactAutocomplete(
      key: ValueKey('sales_customer_info'),
      // Pass the required parameters
      contactTypeToAdd: ContactType.customer, // Specify type to add
      selectedContact:
          provider.selectedContact, // Pass selected contact from SalesProvider
      onContactSelected: (contact) {
        provider.setSelectedContact(contact); // Update SalesProvider
        onCustomerSelected(); // Call original callback
      },
    );
  }

  Widget _buildCreditUsageNotification(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(top: Sizes.height_12),
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: Colors.green.withAlpha(10),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: Colors.green.withAlpha(30)),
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
