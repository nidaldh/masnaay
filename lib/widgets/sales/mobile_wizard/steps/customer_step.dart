import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/utils/user_manager.dart';

class CustomerStep extends StatelessWidget {
  final SalesProvider provider;

  const CustomerStep({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final customersEnabled = UserManager.store?.enableCustomers ?? false;
    if (!customersEnabled) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Text(
            'customerData'.tr(),
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ContactAutocomplete(
            contactTypeToAdd: ContactType.customer,
            selectedContact: provider.selectedContact,
            onContactSelected: (contact) =>
                provider.setSelectedContact(contact),
          ),
          if (provider.selectedContact != null) ...[
            SizedBox(height: Sizes.height_16),
            _buildSelectedContactInfo(context),
          ]
        ],
      ),
    );
  }

  Widget _buildSelectedContactInfo(BuildContext context) {
    final contact = provider.selectedContact!;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: Sizes.size_20,
            child: Text(contact.name.isNotEmpty ? contact.name[0] : '?'),
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Sizes.height_4,
              children: [
                Text(contact.name,
                    style: Theme.of(context).textTheme.titleSmall),
                if (contact.phone.isNotEmpty) Text(contact.phone),
                if (contact.address != null && contact.address!.isNotEmpty)
                  Text(contact.address!),
              ],
            ),
          ),
          TextButton(
            onPressed: () => provider.setSelectedContact(null),
            child: Text('goBack'.tr()),
          ),
        ],
      ),
    );
  }
}
