import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';
import 'package:mahaly/widgets/payment/common_payment_sections.dart';
import 'package:mahaly/widgets/payment/payment_components.dart';
import 'package:mahaly/widgets/sales/check_form.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:easy_localization/easy_localization.dart';

/// Mobile layout for payment screen - single column with scrollable content
class MobilePaymentLayout extends StatefulWidget {
  final BasePaymentProvider paymentProvider;
  final VoidCallback onSubmit;
  final bool isPayable;
  final Widget? discountWidget;
  final bool showCustomerAutocomplete;
  final bool showPaymentDirectionToggle;
  final bool enableContactSelection;

  const MobilePaymentLayout({
    super.key,
    required this.paymentProvider,
    required this.onSubmit,
    required this.isPayable,
    this.discountWidget,
    required this.showCustomerAutocomplete,
    this.showPaymentDirectionToggle = true,
    this.enableContactSelection = false,
  });

  @override
  State<MobilePaymentLayout> createState() => _MobilePaymentLayoutState();
}

class _MobilePaymentLayoutState extends State<MobilePaymentLayout> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.paddingAll_15,
          children: [
            SizedBox.shrink(),
            if (widget.enableContactSelection) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonPaymentSections.buildContactSelection(
                    context,
                    widget.paymentProvider,
                  ),
                ],
              ),
            ],
            // Payment Direction Toggle Section
            if (widget.showPaymentDirectionToggle) ...[
              CommonPaymentSections.buildPaymentDirectionToggle(
                theme,
                widget.paymentProvider,
              ),
            ],
            buildPaymentSummary(theme, widget.paymentProvider, useIcons: false),

            SizedBox(height: Sizes.paddingAll_15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildCashSection(
                  theme,
                  widget.paymentProvider,
                  widget.paymentProvider.notifyListeners,
                ),
              ],
            ),

            // Available Checks Section
            if (UserManager.store?.enableChecks ?? false) ...[
              if (widget.paymentProvider.paymentDirection ==
                  PaymentDirection.pay)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'availableChecks'.tr(),
                      icon: Icons.check_circle_outline,
                      theme: theme,
                    ),
                    const Divider(),
                    SizedBox(height: Sizes.paddingAll_10),
                    buildEnhancedChecksSection(theme, widget.paymentProvider),
                  ],
                ),
              SizedBox(height: Sizes.paddingAll_15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CheckForm(paymentProvider: widget.paymentProvider),
                ],
              ),
            ],

            // Display error messages if any
            if (widget.paymentProvider.errorMessages != null &&
                widget.paymentProvider.errorMessages!.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withAlpha(10),
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                  border: Border.all(
                    color: theme.colorScheme.error,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: theme.colorScheme.error,
                          size: 20,
                        ),
                        SizedBox(width: Sizes.paddingAll_8),
                        Text(
                          'dataError'.tr(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Sizes.paddingAll_8),
                    Text(
                      widget.paymentProvider.errorMessages!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            SizedBox(
                height: Sizes.paddingAll_15), // Added for spacing before note

            // Note Section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('notes'.tr(), style: theme.textTheme.titleMedium),
                SizedBox(height: Sizes.paddingAll_10),
                TextFormField(
                  controller: widget.paymentProvider.noteController,
                  decoration: InputDecoration(
                    hintText: 'addNoteOptional'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                  ),
                  maxLines: 3,
                ),
              ],
            ),

            SizedBox(height: Sizes.paddingAll_15),

            // Payment Date Section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DateDropdowns(
                  title: 'paymentDate'.tr(),
                  selectedDate: widget.paymentProvider.paymentDate,
                  onDateChanged: (DateTime? newDate) {
                    if (newDate != null) {
                      widget.paymentProvider.paymentDate = newDate;
                      widget.paymentProvider.notifyListeners();
                    }
                  },
                  yearsInPast: 2,
                  yearsInFuture: 0, // Don't allow future dates
                ),
              ],
            ),

            SizedBox(height: Sizes.paddingAll_20),
            buildSubmitButton(
              theme: theme,
              context: context,
              onSubmit: widget.onSubmit,
              label: 'finishButton'.tr(),
            ),
            SizedBox(height: Sizes.paddingAll_16),
          ],
        ),
      ),
    );
  }
}
