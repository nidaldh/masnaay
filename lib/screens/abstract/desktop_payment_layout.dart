import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';
import 'package:mahaly/widgets/payment/common_payment_sections.dart';
import 'package:mahaly/widgets/payment/payment_components.dart';
import 'package:mahaly/widgets/sales/check_form.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:easy_localization/easy_localization.dart';

class DesktopPaymentLayout extends StatefulWidget {
  final BasePaymentProvider paymentProvider;
  final VoidCallback onSubmit;
  final bool isPayable;
  final Widget? discountWidget;
  final bool showCustomerAutocomplete;
  final bool showPaymentDirectionToggle;
  final bool enableContactSelection;

  const DesktopPaymentLayout({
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
  State<DesktopPaymentLayout> createState() => _DesktopPaymentLayoutState();
}

class _DesktopPaymentLayoutState extends State<DesktopPaymentLayout> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = ResponsiveUtils.getPaddingForScreenType(context);
    final int leftFlex = ResponsiveUtils.isLargeScreen(context) ? 2 : 3;
    final int rightFlex = ResponsiveUtils.isLargeScreen(context) ? 3 : 4;

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Sizes.paddingAll_15,
        children: [
          Expanded(
            flex: leftFlex,
            child: _buildLeftColumn(theme),
          ),
          Expanded(
            flex: rightFlex,
            child: _buildRightColumn(theme),
          ),
        ],
      ),
    );
  }

  /// Left column with payment summary, customer details, and submit button
  Widget _buildLeftColumn(ThemeData theme) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Contact Selection Section (if enabled)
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
            SizedBox(height: Sizes.paddingAll_15),
          ],

          // Payment Direction Toggle Section
          if (widget.showPaymentDirectionToggle) ...[
            CommonPaymentSections.buildPaymentDirectionToggle(
              theme,
              widget.paymentProvider,
            ),
            SizedBox(height: Sizes.paddingAll_15),
          ],

          // Error Messages Section (if any)
          if (widget.paymentProvider.errorMessages != null &&
              widget.paymentProvider.errorMessages!.isNotEmpty) ...[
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
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                        size: 24,
                      ),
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
            SizedBox(height: Sizes.paddingAll_15),
          ],

          // Payment Summary Section
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildPaymentSummary(theme, widget.paymentProvider,
                    useIcons: true),
              ],
            ),
          ),
          SizedBox(height: Sizes.paddingAll_15),

          // Customer Section (if enabled)
          if (widget.showCustomerAutocomplete &&
              !widget.enableContactSelection) ...[
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: "customerDetails".tr(),
                    icon: Icons.person,
                    theme: theme,
                  ),
                  const Divider(),
                  SizedBox(height: Sizes.paddingAll_10),
                  // Display customer info if available
                  if (widget.paymentProvider.selectedContact != null)
                    _buildContactInfoCard(
                        widget.paymentProvider.selectedContact),
                ],
              ),
            ),
            SizedBox(height: Sizes.paddingAll_15),
          ],

          // Note Section
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("notes".tr(), style: theme.textTheme.titleMedium),
                SizedBox(height: Sizes.paddingAll_10),
                TextFormField(
                  controller: widget.paymentProvider.noteController,
                  decoration: InputDecoration(
                    hintText: "addNoteOptional".tr(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          SizedBox(height: Sizes.paddingAll_15),

          // Payment Date Section
          SectionCard(
            child: Column(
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
          ),
          SizedBox(height: Sizes.paddingAll_15),

          // Discount Widget (if provided)
          if (widget.discountWidget != null) ...[
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: "discount".tr(),
                    icon: Icons.discount,
                    theme: theme,
                  ),
                  const Divider(),
                  SizedBox(height: Sizes.paddingAll_10),
                  widget.discountWidget!,
                ],
              ),
            ),
            SizedBox(height: Sizes.paddingAll_15),
          ],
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

  /// Right column with payment methods and related forms
  Widget _buildRightColumn(ThemeData theme) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.paddingAll_15,
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: "cashPayment".tr(),
                  icon: Icons.money,
                  theme: theme,
                ),
                const Divider(),
                SizedBox(height: Sizes.paddingAll_10),
                buildCashSection(
                  theme,
                  widget.paymentProvider,
                  widget.paymentProvider.notifyListeners,
                ),
              ],
            ),
          ),
          if (UserManager.store?.enableChecks ?? false) ...[
            if (widget.paymentProvider.paymentDirection == PaymentDirection.pay)
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: "availableChecks".tr(),
                      icon: Icons.check_circle_outline,
                      theme: theme,
                    ),
                    const Divider(),
                    SizedBox(height: Sizes.paddingAll_10),
                    buildEnhancedChecksSection(theme, widget.paymentProvider),
                  ],
                ),
              ),
            SectionCard(
              child: CheckForm(paymentProvider: widget.paymentProvider),
            ),
          ],
        ],
      ),
    );
  }
}
