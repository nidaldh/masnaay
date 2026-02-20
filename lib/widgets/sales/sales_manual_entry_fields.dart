import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:easy_localization/easy_localization.dart';

class SalesManualEntryFields extends StatelessWidget {
  final SalesProvider provider;
  final bool isEdit;

  const SalesManualEntryFields({
    super.key,
    required this.provider,
    this.isEdit = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Total amount input
        if (!provider.hasProducts)
          CustomizedInputField(
            key: ValueKey('sales_final_total'),
            labelText: 'finalTotal'.tr(),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            controller: provider.totalController,
            icon: Icons.monetization_on,
            onChanged: (_) => provider.notifyListeners(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'salesEnterValidFinalTotal'.tr();
              }
              return null;
            },
          ),

        SizedBox(height: Sizes.height_16),

        // Notes input with edit mode warning
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomizedInputField(
              key: ValueKey('notes'),
              labelText: !provider.hasProducts
                  ? 'notesRequired'.tr()
                  : 'notesOptional'.tr(),
              controller: provider.noteController,
              icon: Icons.note,
              maxLines: 3,
              onChanged: (_) => provider.notifyListeners(),
              validator: isEdit
                  ? null
                  : (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'salesNotesRequiredError'.tr();
                      }
                      return null;
                    },
            ),

            // Show info message when editing
            if (isEdit) ...[
              SizedBox(height: Sizes.height_8),
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_12),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(width: Sizes.width_8),
                    Expanded(
                      child: Text(
                        'salesEditNotesInfo'.tr(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
