import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';

/// Component for displaying the order summary and discount section
class OrderSummarySection extends StatelessWidget {
  final SalesProvider provider;

  const OrderSummarySection({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: OrderSummaryUtils.getSectionDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderSummaryUtils.buildSectionHeader(
              context, 'ملخص الطلب', Icons.summarize),
          SizedBox(height: Sizes.height_12),

          // Product count and subtotal
          OrderSummaryUtils.buildSummaryItem(
            context,
            'عدد المنتجات:',
            '${provider.selectedProducts.length}',
          ),
          OrderSummaryUtils.buildSummaryItem(
            context,
            'المجموع الفرعي:',
            numberFormatter.format(provider.getTotalPrice),
          ),

          // Discount Section
          _buildDiscountSection(context),

          // Total amount
          Divider(height: 24),
          OrderSummaryUtils.buildSummaryItem(
            context,
            'الإجمالي:',
            numberFormatter.format(provider.netTotalPrice),
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountSection(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: Sizes.height_12),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.only(bottom: Sizes.height_8),
          title: Row(
            children: [
              Icon(
                Icons.discount_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              SizedBox(width: 8),
              Text(
                'إضافة خصم',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (provider.discountAmount > 0) _buildDiscountBadge(context),
            ],
          ),
          children: [
            _buildDiscountInput(context),
          ],
        ),

        // Display discount if exists
        if (provider.discountAmount > 0)
          OrderSummaryUtils.buildSummaryItem(
            context,
            'الخصم:',
            '- ${numberFormatter.format(provider.discountAmount)}',
            isDiscount: true,
          ),
      ],
    );
  }

  Widget _buildDiscountBadge(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          numberFormatter.format(provider.discountAmount),
          style: TextStyle(
            color: Colors.green.shade800,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDiscountInput(BuildContext context) {
    final theme = Theme.of(context);

    return CustomizedInputField(
      controller: provider.discountAmountController,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_12,
          vertical: Sizes.paddingAll_12,
        ),
        hintText: 'أدخل قيمة الخصم',
        prefixIcon: Icon(Icons.money, color: theme.colorScheme.primary),
        filled: true,
        fillColor: theme.colorScheme.surface,
      ),
      keyboardType: TextInputType.number,
      onChanged: (_) => provider.notifyListeners(),
    );
  }
}
