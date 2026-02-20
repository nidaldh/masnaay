import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';
import 'package:mahaly/widgets/payment/common_payment_sections.dart';
import 'package:mahaly/widgets/payment/payment_components.dart';
import 'package:mahaly/widgets/sales/check_form.dart';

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
        children: [
          // Left column - Payment summary and customer info
          Expanded(
            flex: leftFlex,
            child: _buildLeftColumn(theme),
          ),
          SizedBox(width: Sizes.paddingAll_20),
          // Right column - Payment methods and details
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
                color: theme.colorScheme.error.withOpacity(0.1),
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
                        'خطأ في البيانات',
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
                SectionHeader(
                  title: 'ملخص الدفع',
                  icon: Icons.summarize,
                  theme: theme,
                ),
                const Divider(),
                SizedBox(height: Sizes.paddingAll_10),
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
                    title: 'بيانات العميل',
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

          // Discount Widget (if provided)
          if (widget.discountWidget != null) ...[
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'الخصم',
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
            label: 'إتمام عملية الدفع',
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

  Widget _buildContactSelection(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'اختر جهة الاتصال',
          style: theme.textTheme.titleSmall,
        ),
        SizedBox(height: Sizes.height_8),
        ContactAutocomplete(
          // Allow both types since we're not filtering by contact type
          contactTypeToAdd: ContactType.customer,
          // Default type for new contacts
          selectedContact: widget.paymentProvider.selectedContact,
          onContactSelected: (contact) {
            setState(() {
              widget.paymentProvider.selectedContact = contact;
              widget.paymentProvider.notifyListeners();
            });
          },
          labelText: 'اسم جهة الاتصال',
          hintText: 'ابحث عن اسم جهة الاتصال',
        ),
      ],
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
              Text('رقم الهاتف: ${contactModel.phone}',
                  style: theme.textTheme.bodyMedium),
            if (contactModel.cityName != null &&
                contactModel.cityName!.isNotEmpty)
              Text('المدينة: ${contactModel.cityName}',
                  style: theme.textTheme.bodyMedium),
            if (contactModel.address != null &&
                contactModel.address!.isNotEmpty)
              Text('العنوان: ${contactModel.address}',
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
        children: [
          SizedBox(height: Sizes.paddingAll_15),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'الدفع النقدي',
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

          // Available Checks Section
          if (UserManager.store?.enableChecks ?? false) ...[
            if (widget.paymentProvider.paymentDirection == PaymentDirection.pay)
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'الشيكات المتاحة',
                      icon: Icons.check_circle_outline,
                      theme: theme,
                    ),
                    const Divider(),
                    SizedBox(height: Sizes.paddingAll_10),
                    buildEnhancedChecksSection(theme, widget.paymentProvider),
                  ],
                ),
              ),
            SizedBox(height: Sizes.paddingAll_15),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CheckForm(paymentProvider: widget.paymentProvider),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentDirectionToggle(ThemeData theme) {
    final isReceive =
        widget.paymentProvider.paymentDirection == PaymentDirection.receive;

    return Row(
      // Using Row for desktop layout
      children: [
        Expanded(
          child: _buildDirectionOption(
            theme,
            title: 'استلام',
            icon: Icons.arrow_downward,
            isSelected: isReceive,
            onTap: () {
              setState(() {
                widget.paymentProvider.paymentDirection =
                    PaymentDirection.receive;
                widget.paymentProvider.notifyListeners();
              });
            },
          ),
        ),
        SizedBox(width: Sizes.paddingAll_10),
        Expanded(
          child: _buildDirectionOption(
            theme,
            title: 'دفع',
            icon: Icons.arrow_upward,
            isSelected: !isReceive,
            onTap: () {
              setState(() {
                widget.paymentProvider.paymentDirection = PaymentDirection.pay;
                widget.paymentProvider.notifyListeners();
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDirectionOption(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Sizes.radius_10),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_12,
          vertical: Sizes.paddingAll_16,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.secondary.withOpacity(0.2)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(Sizes.radius_10),
          border: Border.all(
            color:
                isSelected ? theme.colorScheme.secondary : theme.dividerColor,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.secondary
                  : theme.primaryColorDark.withOpacity(0.6),
              size: 24,
            ),
            SizedBox(height: Sizes.paddingAll_8),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? theme.colorScheme.secondary
                    : theme.primaryColorDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
