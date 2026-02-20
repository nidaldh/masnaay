import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:easy_localization/easy_localization.dart';

class ContactFilterSection extends StatelessWidget {
  final ContactModel? selectedContact;
  final Function(ContactModel?) onContactChanged;

  const ContactFilterSection({
    super.key,
    required this.selectedContact,
    required this.onContactChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'filterByContact'.tr()),
        SizedBox(height: Sizes.height_12),
        ContactAutocomplete(
          onContactSelected: (contact) {
            onContactChanged(contact);
          },
          selectedContact: selectedContact,
          contactTypeToAdd: ContactType.customer,
          hintText: 'selectContact',
          showAddContactButton: false,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
