import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';

import 'package:mahaly/widgets/payment/payment_components.dart';
import 'package:mahaly/widgets/payment/common_payment_sections.dart';
import 'package:mahaly/widgets/payment/payment_method_chips_selector.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:easy_localization/easy_localization.dart';

class DesktopPaymentLayout extends StatefulWidget {
  final BasePaymentProvider paymentProvider;
  final VoidCallback onSubmit;
  final bool isPayable;
  final bool showCustomerAutocomplete;
  final bool showPaymentDirectionToggle;
  final bool enableContactSelection;

  const DesktopPaymentLayout({
    super.key,
    required this.paymentProvider,
    required this.onSubmit,
    required this.isPayable,
    required this.showCustomerAutocomplete,
    this.showPaymentDirectionToggle = true,
    this.enableContactSelection = false,
  });

  @override
  State<DesktopPaymentLayout> createState() => _DesktopPaymentLayoutState();
}

class _DesktopPaymentLayoutState extends State<DesktopPaymentLayout> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = ResponsiveUtils.getPaddingForScreenType(context);

    return Padding(
      padding: padding,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: _buildSelectionColumn(theme),
            ),
            const VerticalDivider(width: 48),
            // Left Column: Contact, Inputs, and Summary
            Expanded(
              flex: 6,
              child: _buildDetailsColumn(theme),
            ),

            // Right Column: Method Selection, Checks, and Dates
          ],
        ),
      ),
    );
  }

  /// Column with method selection, checks, and metadata
  Widget _buildSelectionColumn(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(20),
        borderRadius: BorderRadius.circular(Sizes.radius_16),
        border:
            Border.all(color: theme.colorScheme.outlineVariant.withAlpha(50)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.paddingAll_15,
          children: [
            // Contact Selection Section (if enabled)
            if (widget.enableContactSelection)
              CommonPaymentSections.buildContactSelection(
                context,
                widget.paymentProvider,
              ),

            // Customer Section (if enabled but direct selection is off)
            if (widget.showCustomerAutocomplete &&
                !widget.enableContactSelection) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: "customerDetails".tr(),
                    icon: Icons.person,
                    theme: theme,
                  ),
                  const Divider(),
                  SizedBox(height: Sizes.paddingAll_10),
                  if (widget.paymentProvider.selectedContact != null)
                    _buildContactInfoCard(
                        widget.paymentProvider.selectedContact),
                ],
              ),
            ],

            // Payment Date Section
            DateDropdowns(
              title: 'paymentDate'.tr(),
              selectedDate: widget.paymentProvider.paymentDate,
              onDateChanged: (DateTime? newDate) {
                if (newDate != null) {
                  widget.paymentProvider.updatePaymentDate(newDate);
                }
              },
              yearsInPast: 2,
              yearsInFuture: 0,
            ),

            // Payment Direction Toggle Section
            if (widget.showPaymentDirectionToggle)
              CommonPaymentSections.buildPaymentDirectionToggle(
                theme,
                widget.paymentProvider,
                useCard: false,
              ),

            // Note Section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("notes".tr(), style: theme.textTheme.titleMedium),
                SizedBox(height: Sizes.paddingAll_10),
                TextFormField(
                  controller: widget.paymentProvider.noteController,
                  decoration: InputDecoration(
                    hintText: "addNoteOptional".tr(),
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                  ),
                  maxLines: 2,
                ),
              ],
            ),

            // Summary Section
            buildPaymentSummary(theme, widget.paymentProvider, useIcons: true),

            buildSubmitButton(
              theme: theme,
              context: context,
              onSubmit: widget.onSubmit,
              label: "completePaymentProcess".tr(),
              height: ResponsiveUtils.getValueForScreenType(
                context: context,
                mobile: Sizes.height_50,
                desktop: Sizes.height_60,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Column with contact selection, active inputs, and summary
  Widget _buildDetailsColumn(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(20),
        borderRadius: BorderRadius.circular(Sizes.radius_16),
        border:
            Border.all(color: theme.colorScheme.outlineVariant.withAlpha(50)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.paddingAll_15,
          children: [
            // Error Messages Section
            if (widget.paymentProvider.errorMessages != null &&
                widget.paymentProvider.errorMessages!.isNotEmpty)
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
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
                        Icon(Icons.error_outline,
                            color: theme.colorScheme.error, size: 24),
                        SizedBox(width: Sizes.paddingAll_10),
                        Text(
                          "dataError".tr(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Sizes.paddingAll_10),
                    Text(
                      widget.paymentProvider.errorMessages!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ),

            // Payment Method Chips
            PaymentMethodChipsSelector(provider: widget.paymentProvider),

            // MultiPaymentMethodWidget (showing just the amount inputs)
            MultiPaymentMethodWidget(
              provider: widget.paymentProvider,
              showSelector: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfoCard(dynamic contact) {
    if (contact == null) return const SizedBox.shrink();

    final contactModel = contact as ContactModel;
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              contactModel.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_4),
            if (contactModel.phone.isNotEmpty)
              Text('${"phoneNumber".tr()}: ${contactModel.phone}',
                  style: theme.textTheme.bodyMedium),
            if (contactModel.cityName != null &&
                contactModel.cityName!.isNotEmpty)
              Text('${"cityLabel".tr()}: ${contactModel.cityName}',
                  style: theme.textTheme.bodyMedium),
            if (contactModel.address != null &&
                contactModel.address!.isNotEmpty)
              Text('${"addressLabel".tr()}: ${contactModel.address}',
                  style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
