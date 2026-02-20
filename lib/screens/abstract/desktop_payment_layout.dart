import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/providers/contact_payment_provider.dart'; // Import for PaymentDirection
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/customer_autocomplete.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';
import 'package:mahaly/widgets/payment/payment_components.dart';
import 'package:mahaly/widgets/sales/check_form.dart';

/// Desktop layout for payment screen - Enhanced two-column layout with improved organization
class DesktopPaymentLayout extends StatefulWidget {
  final BasePaymentProvider paymentProvider;
  final VoidCallback onSubmit;
  final bool isPayable;
  final Widget? discountWidget;
  final bool showCustomerAutocomplete;
  final bool showPaymentDirectionToggle;

  const DesktopPaymentLayout({
    super.key,
    required this.paymentProvider,
    required this.onSubmit,
    required this.isPayable,
    this.discountWidget,
    required this.showCustomerAutocomplete,
    this.showPaymentDirectionToggle = true,
  });

  @override
  State<DesktopPaymentLayout> createState() => _DesktopPaymentLayoutState();
}

class _DesktopPaymentLayoutState extends State<DesktopPaymentLayout> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = ResponsiveUtils.getPaddingForScreenType(context);
    final screenWidth = MediaQuery.of(context).size.width;

    // Determine column ratio based on screen width for more adaptive layout
    final int leftFlex = screenWidth > 1200 ? 2 : 3;
    final int rightFlex = screenWidth > 1200 ? 3 : 4;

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
          // Payment Direction Toggle Section
          if (widget.showPaymentDirectionToggle) ...[
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'اتجاه الدفع',
                    icon: Icons.swap_horiz, // Using a relevant icon
                    theme: theme,
                  ),
                  const Divider(),
                  SizedBox(height: Sizes.paddingAll_10),
                  _buildPaymentDirectionToggle(theme),
                ],
              ),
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
          if (widget.showCustomerAutocomplete) ...[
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
                  CustomerAutocomplete(
                    onContactSelected: (_) => setState(() {}),
                  ),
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

  /// Right column with payment methods and related forms
  Widget _buildRightColumn(ThemeData theme) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Payment Method Selection
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'طرق الدفع',
                  icon: Icons.payment,
                  theme: theme,
                ),
                const Divider(),
                SizedBox(height: Sizes.paddingAll_10),
                buildPaymentMethodSelector(
                  theme,
                  widget.paymentProvider,
                  widget.paymentProvider.notifyListeners,
                ),
              ],
            ),
          ),

          // Cash Payment Section
          if (widget.paymentProvider.selectedPaymentMethods
              .contains(PaymentEnum.cash)) ...[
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
          ],

          // Available Checks Section
          if (widget.paymentProvider.selectedPaymentMethods
                  .contains(PaymentEnum.checks) &&
              widget.paymentProvider.availableChecks.isNotEmpty) ...[
            SizedBox(height: Sizes.paddingAll_15),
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
          ],

          // Check Form Section
          if (widget.paymentProvider.selectedPaymentMethods
              .contains(PaymentEnum.checks)) ...[
            SizedBox(height: Sizes.paddingAll_15),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'إضافة شيك جديد',
                    icon: Icons.add_circle_outline,
                    theme: theme,
                  ),
                  const Divider(),
                  SizedBox(height: Sizes.paddingAll_10),
                  CheckForm(
                    paymentProvider: widget.paymentProvider,
                    isPayable: widget.isPayable,
                  ),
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

                // Fetch checks when switching to receive direction if checks are selected
                if (widget.paymentProvider.selectedPaymentMethods
                    .contains(PaymentEnum.checks)) {
                  widget.paymentProvider.fetchAvailableChecks();
                }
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

                // Fetch checks when switching to pay direction if checks are selected
                if (widget.paymentProvider.selectedPaymentMethods
                    .contains(PaymentEnum.checks)) {
                  widget.paymentProvider.fetchAvailableChecks();
                }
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
