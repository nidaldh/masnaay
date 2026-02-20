import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/providers/contact_payment_provider.dart'; // Import for PaymentDirection
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/customer_autocomplete.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';
import 'package:mahaly/widgets/payment/payment_components.dart';
import 'package:mahaly/widgets/sales/check_form.dart';

/// Mobile layout for payment screen - single column with scrollable content
class MobilePaymentLayout extends StatefulWidget {
  final BasePaymentProvider paymentProvider;
  final VoidCallback onSubmit;
  final bool isPayable;
  final Widget? discountWidget;
  final bool showCustomerAutocomplete;
  final bool showPaymentDirectionToggle;

  const MobilePaymentLayout({
    super.key,
    required this.paymentProvider,
    required this.onSubmit,
    required this.isPayable,
    this.discountWidget,
    required this.showCustomerAutocomplete,
    this.showPaymentDirectionToggle = true,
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
          children: [
            if (widget.showPaymentDirectionToggle) ...[
              _buildPaymentDirectionToggle(theme),
              SizedBox(height: Sizes.paddingAll_15),
            ],
            SectionCard(
              child: buildPaymentSummary(theme, widget.paymentProvider,
                  useIcons: false),
            ),
            SizedBox(height: Sizes.paddingAll_15),

            // Display error messages if any
            if (widget.paymentProvider.errorMessages != null &&
                widget.paymentProvider.errorMessages!.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_12),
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
                          size: 20,
                        ),
                        SizedBox(width: Sizes.paddingAll_8),
                        Text(
                          'خطأ في البيانات',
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
              SizedBox(height: Sizes.paddingAll_15),
            ],

            buildPaymentMethodSelector(
              theme,
              widget.paymentProvider,
              widget.paymentProvider.notifyListeners,
            ),
            if (widget.showCustomerAutocomplete) ...[
              SizedBox(height: Sizes.paddingAll_15),
              CustomerAutocomplete(
                onContactSelected: (_) => setState(() {}),
              ),
            ],
            if (widget.paymentProvider.selectedPaymentMethods
                .contains(PaymentEnum.cash)) ...[
              SizedBox(height: Sizes.paddingAll_15),
              buildCashSection(
                theme,
                widget.paymentProvider,
                widget.paymentProvider.notifyListeners,
              ),
            ],
            if (widget.paymentProvider.selectedPaymentMethods
                    .contains(PaymentEnum.checks) &&
                widget.paymentProvider.availableChecks.isNotEmpty) ...[
              SizedBox(height: Sizes.paddingAll_15),
              buildChecksSection(theme, widget.paymentProvider),
            ],
            if (widget.paymentProvider.selectedPaymentMethods
                .contains(PaymentEnum.checks)) ...[
              SizedBox(height: Sizes.paddingAll_15),
              CheckForm(
                paymentProvider: widget.paymentProvider,
                isPayable: widget.isPayable,
              ),
            ],
            if (widget.discountWidget != null) ...[
              SizedBox(height: Sizes.paddingAll_15),
              widget.discountWidget!,
            ],
            SizedBox(height: Sizes.paddingAll_20),
            buildSubmitButton(
              theme: theme,
              context: context,
              onSubmit: widget.onSubmit,
              label: 'انهاء',
            ),
            SizedBox(height: Sizes.paddingAll_16),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDirectionToggle(ThemeData theme) {
    final isReceive =
        widget.paymentProvider.paymentDirection == PaymentDirection.receive;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'اتجاه الدفع',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColorDark,
              ),
            ),
            SizedBox(height: Sizes.paddingAll_10),
            Row(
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

                        // Fetch checks when switching to pay direction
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
                        widget.paymentProvider.paymentDirection =
                            PaymentDirection.pay;
                        widget.paymentProvider.notifyListeners();

                        // Fetch checks when switching to pay direction
                        if (widget.paymentProvider.selectedPaymentMethods
                            .contains(PaymentEnum.checks)) {
                          widget.paymentProvider.fetchAvailableChecks();
                        }
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
