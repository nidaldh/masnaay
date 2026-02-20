import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';
import 'package:easy_localization/easy_localization.dart';

/// Component for displaying the order summary and discount section
/// Supports both product-based and manual total entry modes
class OrderSummarySection extends StatelessWidget {
  final SalesProvider provider;

  const OrderSummarySection({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: OrderSummaryUtils.getSectionDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Conditional summary based on mode
          if (provider.hasProducts) ...[
            // Product mode summary
            OrderSummaryUtils.buildSummaryItem(
              context,
              'productCount'.tr(),
              '${provider.selectedProducts.length}',
            ),
          ] else ...[
            // Manual entry mode summary
            OrderSummaryUtils.buildSummaryItem(
              context,
              'manualEntryMode'.tr(),
              'salesWithoutProductsEnabled'.tr(),
            ),
          ],

          _buildDiscountSection(context),
          if (provider.getTotalPrice != provider.netTotalPrice) ...[
            OrderSummaryUtils.buildSummaryItem(
              context,
              'subtotal'.tr(),
              numberFormatter.format(provider.getTotalPrice),
            ),
          ],
          // Display discount if exists
          if (provider.discountAmount > 0)
            OrderSummaryUtils.buildSummaryItem(
              context,
              'discount'.tr(),
              '- ${numberFormatter.format(provider.discountAmount)}',
              isDiscount: true,
            ),
          // Net total amount
          if (provider.getTotalPrice > 0 || provider.discountAmount > 0) ...[
            OrderSummaryUtils.buildSummaryItem(
              context,
              'netTotal'.tr(),
              numberFormatter.format(provider.netTotalPrice),
            ),
          ],

          if (provider.contactCredit > 0) ...[
            OrderSummaryUtils.buildSummaryItem(
              context,
              'usedCredit'.tr(),
              numberFormatter.format(provider.contactCredit),
              isDiscount: true,
            ),
          ],
          OrderSummaryUtils.buildSummaryItem(
            context,
            'requiredAmount'.tr(),
            numberFormatter.format(provider.requiredAmount),
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: Sizes.height_12),
        CustomizedInputField(
          controller: provider.discountAmountController,
          labelText: 'discount'.tr(),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => provider.notifyListeners(),
        ),
      ],
    );
  }
}
