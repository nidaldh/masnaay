import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';

/// Component for displaying payment options and handling payment logic
class PaymentSection extends StatelessWidget {
  final SalesProvider provider;
  final bool compactLayout;
  final bool isFullyPaid;
  final ValueChanged<bool> onFullyPaidChanged;

  const PaymentSection({
    super.key,
    required this.provider,
    required this.compactLayout,
    required this.isFullyPaid,
    required this.onFullyPaidChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Don't show payment section if nothing to pay
    if (provider.requiredAmount <= 0) return SizedBox.shrink();

    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: OrderSummaryUtils.getSectionDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderSummaryUtils.buildSectionHeader(
              context, 'خيارات الدفع', Icons.payments_outlined),
          SizedBox(height: Sizes.height_12),

          // Payment info cards showing required and paid amounts
          _buildPaymentInfoCards(context),
          SizedBox(height: Sizes.height_16),

          // Payment options (full/partial)
          _buildPaymentOptions(context),

          // Partial payment input fields (shown only when partial payment selected)
          _buildPartialPaymentFields(context),
        ],
      ),
    );
  }

  Widget _buildPaymentInfoCards(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Row(
      children: [
        // Required amount card
        Expanded(
          child: Container(
            padding: EdgeInsets.all(
                compactLayout ? Sizes.paddingAll_10 : Sizes.paddingAll_12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Row(
              children: [
                Icon(Icons.shopping_cart,
                    color: theme.colorScheme.primary, size: Sizes.iconSize_20),
                SizedBox(width: Sizes.width_8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المبلغ المطلوب',
                      style: textTheme.labelMedium,
                    ),
                    Text(
                      numberFormatter.format(provider.requiredAmount),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        SizedBox(width: Sizes.width_8),

        // Paid amount card
        Expanded(
          child: Container(
            padding: EdgeInsets.all(
                compactLayout ? Sizes.paddingAll_10 : Sizes.paddingAll_12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Row(
              children: [
                Icon(Icons.payments_outlined,
                    color: theme.colorScheme.primary, size: Sizes.iconSize_20),
                SizedBox(width: Sizes.width_8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المبلغ المدفوع',
                      style: textTheme.labelMedium,
                    ),
                    Text(
                      numberFormatter.format(provider.paymentTotal),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOptions(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.height_12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
        child: Column(
          children: [
            // Full payment option
            InkWell(
              onTap: () => onFullyPaidChanged(true),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_12,
                  vertical:
                      compactLayout ? Sizes.paddingAll_10 : Sizes.paddingAll_12,
                ),
                decoration: BoxDecoration(
                  color: isFullyPaid
                      ? theme.colorScheme.primary.withAlpha(20)
                      : null,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Sizes.radius_8),
                    topRight: Radius.circular(Sizes.radius_8),
                  ),
                ),
                child: Row(
                  children: [
                    Radio(
                      value: true,
                      groupValue: isFullyPaid,
                      onChanged: (value) => onFullyPaidChanged(true),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      activeColor: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'الطلب مدفوع بالكامل',
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            isFullyPaid ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    Spacer(),
                    Icon(
                      Icons.check_circle,
                      color: isFullyPaid
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      size: Sizes.iconSize_20,
                    ),
                  ],
                ),
              ),
            ),

            Divider(height: 1, thickness: 1, indent: 0, endIndent: 0),

            // Partial payment option
            InkWell(
              onTap: () => onFullyPaidChanged(false),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_12,
                  vertical:
                      compactLayout ? Sizes.paddingAll_10 : Sizes.paddingAll_12,
                ),
                decoration: BoxDecoration(
                  color: !isFullyPaid
                      ? theme.colorScheme.primary.withAlpha(20)
                      : null,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(Sizes.radius_8),
                    bottomRight: Radius.circular(Sizes.radius_8),
                  ),
                ),
                child: Row(
                  children: [
                    Radio(
                      value: false,
                      groupValue: isFullyPaid,
                      onChanged: (value) => onFullyPaidChanged(false),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      activeColor: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'دفع جزئي',
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            !isFullyPaid ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    Spacer(),
                    Icon(
                      Icons.check_circle,
                      color: !isFullyPaid
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      size: Sizes.iconSize_20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartialPaymentFields(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return AnimatedContainer(
      duration: Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      height: !isFullyPaid ? null : 0,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(),
      child: !isFullyPaid
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cash amount input field
                CustomizedInputField(
                  controller: provider.cashAmountController,
                  labelText: 'المبلغ المدفوع',
                  keyboardType: TextInputType.number,
                  errorText: provider.errorMessages,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    prefixIcon:
                        Icon(Icons.payments, color: theme.colorScheme.primary),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_12,
                      vertical: compactLayout
                          ? Sizes.paddingAll_10
                          : Sizes.paddingAll_12,
                    ),
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                  ),
                  onChanged: (_) => provider.notifyListeners(),
                ),
                SizedBox(height: Sizes.height_10),

                // Remaining amount indicator
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_12,
                    vertical: Sizes.paddingAll_8,
                  ),
                  decoration: BoxDecoration(
                    color: provider.newBalance < 0
                        ? Colors.red.withAlpha(15)
                        : Colors.green.withAlpha(15),
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                    border: Border.all(
                      color: provider.newBalance < 0
                          ? Colors.red.withAlpha(50)
                          : Colors.green.withAlpha(50),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        provider.newBalance < 0
                            ? Icons.error_outline
                            : Icons.check_circle_outline,
                        color: provider.newBalance < 0
                            ? Colors.red
                            : Colors.green,
                        size: Sizes.iconSize_20,
                      ),
                      SizedBox(width: Sizes.width_8),
                      Text(
                        'المبلغ المتبقي: ${numberFormatter.format(provider.newBalance)}',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: provider.newBalance < 0
                              ? Colors.red
                              : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),

                // Customer warning for partial payment
                if (provider.selectedContact == null)
                  Container(
                    margin: EdgeInsets.only(top: Sizes.height_10),
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_12,
                      vertical: Sizes.paddingAll_8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withAlpha(15),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                      border: Border.all(color: Colors.orange.withAlpha(50)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: Colors.orange, size: Sizes.iconSize_20),
                        SizedBox(width: Sizes.width_8),
                        Expanded(
                          child: Text(
                            'يرجى اختيار زبون للطلب غير المدفوع بالكامل',
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            )
          : SizedBox.shrink(),
    );
  }
}
