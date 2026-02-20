import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/purchase/common/purchase_vendor_selection.dart';
import 'package:mahaly/widgets/purchase/common/purchase_type_toggle.dart';
import 'package:mahaly/widgets/purchase/common/purchase_date_selection.dart';
import 'package:mahaly/widgets/purchase/common/purchase_totals_section.dart';
import 'package:mahaly/widgets/purchase/common/purchase_form_fields.dart';
import 'package:mahaly/widgets/purchase/common/purchase_submit_button.dart';
import 'package:mahaly/widgets/purchase/desktop/purchase_product_table.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class DesktopPurchaseLayout extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final ContactModel? selectedVendor;
  final Function(ContactModel?) onVendorSelected;
  final TextEditingController productSearchController;
  final TextEditingController notesController;
  final DateTime selectedDate;
  final Function(DateTime?) onDateChanged;
  final VoidCallback onSubmit;
  final bool isSubmitting;

  const DesktopPurchaseLayout({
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
  State<DesktopPurchaseLayout> createState() => _DesktopPurchaseLayoutState();
}

class _DesktopPurchaseLayoutState extends State<DesktopPurchaseLayout> {
  late final ContactProvider contactProvider;
  late final PurchaseProvider purchaseProvider;
  late final ProductProvider productProvider;

  @override
  void initState() {
    super.initState();
    contactProvider = Provider.of<ContactProvider>(context, listen: false);
    purchaseProvider = Provider.of<PurchaseProvider>(context, listen: false);
    productProvider = Provider.of<ProductProvider>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    final purchaseProvider = Provider.of<PurchaseProvider>(context);

    return Padding(
      padding: ResponsiveUtils.getPaddingForScreenType(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left panel - Purchase summary and vendor selection
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              child: Form(
                key: widget.formKey,
                child: Column(
                  spacing: Sizes.height_16,
                  children: [
                    // Vendor Selection Card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PurchaseVendorSelection(
                              selectedVendor: widget.selectedVendor,
                              onVendorSelected: widget.onVendorSelected,
                            ),
                            SizedBox(height: Sizes.height_16),
                            PurchaseTypeToggle(provider: purchaseProvider),
                          ],
                        ),
                      ),
                    ),

                    // Date Selection Card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_16),
                        child: PurchaseDateSelection(
                          selectedDate: widget.selectedDate,
                          onDateChanged: widget.onDateChanged,
                        ),
                      ),
                    ),

                    // Totals Section
                    if (widget.selectedVendor != null &&
                        (purchaseProvider.selectedProducts.isNotEmpty ||
                            !purchaseProvider.hasProducts))
                      PurchaseTotalsSection(provider: purchaseProvider),

                    // Form Fields Section
                    if (widget.selectedVendor != null) ...[
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: PurchaseFormFields(
                            provider: purchaseProvider,
                            notesController: widget.notesController,
                          ),
                        ),
                      ),

                      // Submit Button
                      PurchaseSubmitButton(
                        onSubmit: widget.onSubmit,
                        isSubmitting: widget.isSubmitting,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          SizedBox(width: Sizes.width_16),
          Expanded(
            flex: 8,
            child: widget.selectedVendor != null
                ? Card(
                    elevation: 2,
                    child: Padding(
                      padding: EdgeInsets.all(Sizes.paddingAll_16),
                      child: PurchaseProductTable(
                        provider: purchaseProvider,
                        productSearchController: widget.productSearchController,
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      'purchaseSelectVendorToContinue'.tr(),
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
