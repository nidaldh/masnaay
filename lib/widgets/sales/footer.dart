import 'package:flutter/material.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/mobile/mobile_sale_widgets.dart';
import 'package:mahaly/widgets/sales/common/order_confirmation_button.dart';
import 'package:easy_localization/easy_localization.dart';

class Footer extends StatefulWidget {
  final SalesProvider salesProvider;
  final dynamic orderId;

  const Footer({
    super.key,
    required this.salesProvider,
    this.orderId,
  });

  @override
  State<Footer> createState() => _FooterState();
}

class _FooterState extends State<Footer> {
  late final SalesProvider salesProvider;

  @override
  void initState() {
    super.initState();
    salesProvider = widget.salesProvider;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Sizes.radius_16)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.25),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, -Sizes.offset_2),
          ),
        ],
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Discount input field
          Padding(
            padding: EdgeInsets.only(bottom: Sizes.height_3),
            child: CustomizedInputField(
              labelText: 'discount'.tr(),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              controller: salesProvider.discountAmountController,
              icon: Icons.discount,
              onChanged: (_) => setState(() {}),
            ),
          ),

          // Summary container
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(Sizes.radius_15),
            ),
            child: Column(
              children: [
                _buildSummaryRow(
                  context,
                  'subtotal'.tr(),
                  salesProvider.getTotalPrice,
                  color: colorScheme.onSurfaceVariant,
                ),
                if (salesProvider.discountAmount > 0)
                  _buildSummaryRow(
                    context,
                    'discount'.tr(),
                    -salesProvider.discountAmount,
                    color: colorScheme.error,
                  ),
                if (salesProvider.netTotalPrice != salesProvider.getTotalPrice)
                  _buildSummaryRow(
                    context,
                    'netTotal'.tr(),
                    salesProvider.netTotalPrice,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                if (salesProvider.contactCredit > 0) ...[
                  _buildSummaryRow(
                    context,
                    'usedCredit'.tr(),
                    -salesProvider.contactCredit,
                    color: colorScheme.error,
                  ),
                  _buildSummaryRow(
                    context,
                    'requiredAmount'.tr(),
                    salesProvider.requiredAmount,
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ]
              ],
            ),
          ),

          if (salesProvider.selectedDate != null) ...[
            SizedBox(height: Sizes.height_12),
            DateDisplayRow(
              selectedDate: salesProvider.selectedDate,
            ),
          ],

          // Date icon and Confirm button row
          Row(
            children: [
              // Date icon button
              SizedBox(
                width: Sizes.height_50,
                height: Sizes.height_50,
                child: IconButton(
                  onPressed: () => DateSelectionModal.show(
                    context,
                    selectedDate: salesProvider.selectedDate,
                    onDateChanged: (_) {
                      salesProvider.setSelectedDate(_);
                      setState(() {});
                    },
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_15),
                    ),
                  ),
                  icon: Icon(
                    Icons.calendar_today,
                    color: colorScheme.onSurfaceVariant,
                    size: Sizes.iconSize_20,
                  ),
                ),
              ),
              SizedBox(width: Sizes.width_8),

              // Confirm button using common component
              Expanded(
                child: SizedBox(
                  height: Sizes.height_50,
                  child: OrderConfirmationButton(
                    provider: salesProvider,
                    orderId: widget.orderId,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    num value, {
    Color? color,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    final formattedValue = numberFormatter.format(value.abs());
    final prefix = (value < 0) ? '-' : '';
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: fontWeight,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            '$prefix$formattedValue',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: fontWeight,
              color: color ?? Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
