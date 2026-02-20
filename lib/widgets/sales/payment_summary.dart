import 'package:flutter/material.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';

class PaymentSummary extends StatelessWidget {
  const PaymentSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final salesProvider = Provider.of<SalesProvider>(context);

    return Card(
      color: theme.cardColor.withValues(alpha: 0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      margin: EdgeInsets.zero,
      elevation: Sizes.elevation_4,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'المجموع الكلي',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColorDark,
                fontSize: Sizes.textSize_18,
              ),
            ),
            SizedBox(height: Sizes.paddingAll_8),

            // Subtle Divider
            Divider(
              color: Colors.grey[300],
              thickness: Sizes.size_1,
            ),
            SizedBox(height: Sizes.paddingAll_12),

            // Subtotal Row
            _buildSummaryRow(
              theme,
              icon: Icons.receipt_long,
              label: 'المجموع الفرعي',
              value: salesProvider.getTotalPrice,
            ),
            SizedBox(height: Sizes.paddingAll_5),

            // Discount Row
            _buildSummaryRow(
              theme,
              icon: Icons.discount,
              label: 'الخصم',
              value: salesProvider.discountAmount,
              isDiscount: true,
            ),
            SizedBox(height: Sizes.paddingAll_5),

            // Net Total Row
            _buildSummaryRow(
              theme,
              icon: Icons.receipt_long,
              label: 'المجموع النهائي',
              value: salesProvider.netTotalPrice,
            ),
            SizedBox(height: Sizes.paddingAll_12),

            // Another Divider
            Divider(
              color: Colors.grey[300],
              thickness: Sizes.size_1,
            ),
            SizedBox(height: Sizes.paddingAll_12),

            // Paid & Remaining Row
            _buildSummaryRow(
              theme,
              icon: Icons.check_circle,
              label: 'المبلغ المدفوع',
              value: salesProvider.getPaidAmount,
            ),
            SizedBox(height: Sizes.paddingAll_5),
            _buildSummaryRow(
              theme,
              icon: Icons.warning,
              label: 'المتبقي',
              value: salesProvider.remainingAmount,
              isRemaining: true,
            ),
          ],
        ),
      ),
    );
  }

  /// Helper widget to build a row containing a label-value pair.
  Widget _buildSummaryRow(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required num value,
    bool isDiscount = false,
    bool isRemaining = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: theme.primaryColorDark, size: Sizes.iconSize_20),
        SizedBox(width: Sizes.paddingAll_8),
        Flexible(
          child: Text(
            '$label: ${numberFormatter.format(value)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: (isDiscount && value > 0) || (isRemaining && value > 0)
                  ? Colors.redAccent
                  : theme.primaryColorDark,
            ),
          ),
        ),
      ],
    );
  }
}
