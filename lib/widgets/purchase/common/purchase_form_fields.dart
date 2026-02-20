import 'package:flutter/material.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseFormFields extends StatelessWidget {
  final PurchaseProvider provider;
  final TextEditingController notesController;
  final bool isCompact;

  const PurchaseFormFields({
    super.key,
    required this.provider,
    required this.notesController,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'details'.tr(),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: isCompact ? Sizes.height_8 : Sizes.height_16),

        // Manual total input for purchases without products
        if (!provider.hasProducts) ...[
          CustomizedInputField(
            key: ValueKey('purchase_final_total'),
            controller: provider.totalController,
            labelText: 'finalTotal'.tr(),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) {
              provider.notifyListeners();
            },
            validator: (value) {
              if (value == null ||
                  value.isEmpty ||
                  double.tryParse(value) == null) {
                return 'purchaseInvalidValue'.tr();
              }
              return null;
            },
          ),
          SizedBox(height: Sizes.height_16),
        ],

        // Discount field
        CustomizedInputField(
          key: ValueKey('purchaseDiscount'),
          controller: provider.discountController,
          labelText: 'discount'.tr(),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) {
            provider.notifyListeners();
          },
          validator: (value) {
            if (value != null &&
                value.isNotEmpty &&
                double.tryParse(value) == null) {
              return 'invalidDiscount'.tr();
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.height_16),

        // Notes field
        CustomizedInputField(
          key: ValueKey('purchase_notes'),
          controller: notesController,
          labelText: !provider.hasProducts
              ? 'notesRequired'.tr()
              : 'notesOptional'.tr(),
          maxLines: 3,
          validator: (value) {
            if (!provider.hasProducts && (value == null || value.isEmpty)) {
              return 'purchaseNotesRequiredError'.tr();
            }
            return null;
          },
        ),
      ],
    );
  }
}
