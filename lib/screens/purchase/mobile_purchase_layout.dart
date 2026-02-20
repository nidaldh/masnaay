import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/purchase/common/purchase_vendor_selection.dart';
import 'package:mahaly/widgets/purchase/common/purchase_type_toggle.dart';
import 'package:mahaly/widgets/purchase/common/purchase_date_selection.dart';
import 'package:mahaly/widgets/purchase/common/purchase_totals_section.dart';
import 'package:mahaly/widgets/purchase/common/purchase_form_fields.dart';
import 'package:mahaly/widgets/purchase/common/purchase_submit_button.dart';
import 'package:mahaly/widgets/purchase/mobile/purchase_product_list.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class MobilePurchaseLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final ContactModel? selectedVendor;
  final Function(ContactModel?) onVendorSelected;
  final TextEditingController productSearchController;
  final TextEditingController notesController;
  final DateTime selectedDate;
  final Function(DateTime?) onDateChanged;

  final VoidCallback onSubmit;
  final bool isSubmitting;

  const MobilePurchaseLayout({
    super.key,
    required this.formKey,
    required this.selectedVendor,
    required this.onVendorSelected,
    required this.productSearchController,
    required this.notesController,
    required this.selectedDate,
    required this.onDateChanged,
    required this.onSubmit,
    required this.isSubmitting,
  });

  @override
  Widget build(BuildContext context) {
    final purchaseProvider = Provider.of<PurchaseProvider>(context);

    return Form(
      key: formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Sizes.height_16,
          children: [
            // Vendor Selection
            PurchaseVendorSelection(
              selectedVendor: selectedVendor,
              onVendorSelected: onVendorSelected,
              isCompact: true,
            ),

            // Purchase Type Toggle
            PurchaseTypeToggle(
              provider: purchaseProvider,
              isCompact: true,
            ),

            // Purchase Form Elements
            if (selectedVendor != null) ...[
              // Product Section
              PurchaseProductList(
                provider: purchaseProvider,
                productSearchController: productSearchController,
              ),

              // Date Selection
              PurchaseDateSelection(
                selectedDate: selectedDate,
                onDateChanged: onDateChanged,
                isCompact: true,
              ),

              // Form Fields (Notes and Discount)
              PurchaseFormFields(
                provider: purchaseProvider,
                notesController: notesController,
                isCompact: true,
              ),

              // Totals Section (only for products mode)
              // if (purchaseProvider.hasProducts)
              ...[
                PurchaseTotalsSection(
                  provider: purchaseProvider,
                  isCompact: true,
                ),
              ],

              // Submit Button
              Center(
                child: PurchaseSubmitButton(
                  onSubmit: onSubmit,
                  isSubmitting: isSubmitting,
                  isFullWidth: false,
                ),
              ),
            ] else ...[
              Padding(
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_20),
                child: Center(
                  child: Text(
                    'purchaseSelectVendorToContinue'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
