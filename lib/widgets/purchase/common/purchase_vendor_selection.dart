import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseVendorSelection extends StatelessWidget {
  final ContactModel? selectedVendor;
  final Function(ContactModel?) onVendorSelected;
  final bool isCompact;

  const PurchaseVendorSelection({
    super.key,
    required this.selectedVendor,
    required this.onVendorSelected,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'purchaseSelectVendor'.tr(),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: isCompact ? Sizes.height_8 : Sizes.height_16),
        ContactAutocomplete(
          contactTypeToAdd: ContactType.vendor,
          selectedContact: selectedVendor,
          onContactSelected: onVendorSelected,
          hintText: 'purchaseEnterVendorName'.tr(),
        ),
      ],
    );
  }
}
