import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import '../utils/confirm_sheet_styles.dart';

/// Contact selection section for the confirm bottom sheet
///
/// Provides customer selection functionality with expansion tile
/// for better space utilization on smaller screens
class ContactSection extends StatelessWidget {
  /// Payment provider containing contact information
  final BasePaymentProvider provider;

  /// Type of contact to add if creating new
  final ContactType? contactTypeToAdd;

  /// Whether to use compact layout
  final bool compactLayout;

  /// Callback when contact is selected
  final ValueChanged<ContactModel?>? onContactSelected;

  const ContactSection({
    super.key,
    required this.provider,
    this.contactTypeToAdd,
    required this.compactLayout,
    this.onContactSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Only show if customers are enabled in store settings
    if (!(UserManager.store?.enableCustomers ?? false)) {
      return const SizedBox.shrink();
    }

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      title: Text(
        'customerData'.tr(),
        style: ConfirmSheetStyles.sectionTitleStyle(context),
      ),
      initiallyExpanded: !compactLayout,
      children: [
        SizedBox(height: Sizes.height_8),
        ContactAutocomplete(
          contactTypeToAdd: contactTypeToAdd ?? ContactType.customer,
          selectedContact: provider.selectedContact,
          onContactSelected: _handleContactSelected,
        ),
      ],
    );
  }

  /// Handles contact selection and updates provider
  void _handleContactSelected(ContactModel? contact) {
    // Update the provider based on its type
    if (provider is SalesProvider) {
      (provider as SalesProvider).setSelectedContact(contact);
    } else {
      provider.selectedContact = contact;
    }

    // Call external callback if provided
    onContactSelected?.call(contact);
  }
}
