import 'package:flutter/material.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class ReturnSummaryCard extends StatelessWidget {
  final ReturnProvider returnProvider;

  const ReturnSummaryCard({
    super.key,
    required this.returnProvider,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.receipt_outlined,
                  color: theme.primaryColor,
                  size: 24,
                ),
                SizedBox(width: Sizes.width_8),
                Text(
                  'ملخص المرتجع',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                ),
              ],
            ),

            SizedBox(height: Sizes.height_16),

            // Return type
            _buildSummaryRow(
              context,
              label: 'نوع المرتجع',
              value: returnProvider.returnType == ReturnType.customer
                  ? 'مرتجع عميل'
                  : 'مرتجع مورد',
              icon: returnProvider.returnType == ReturnType.customer
                  ? Icons.person_outline
                  : Icons.business_outlined,
            ),

            // Contact name if selected
            if (returnProvider.selectedContact != null) ...[
              SizedBox(height: Sizes.height_8),
              _buildSummaryRow(
                context,
                label: returnProvider.returnType == ReturnType.customer
                    ? 'العميل'
                    : 'المورد',
                value: returnProvider.selectedContact!.name,
                icon: Icons.account_circle_outlined,
              ),
            ],

            // Processing method
            SizedBox(height: Sizes.height_8),
            _buildSummaryRow(
              context,
              label: 'طريقة المعالجة',
              value: returnProvider.isNoteOnly
                  ? 'مرتجع بملاحظة فقط'
                  : 'مرتجع بمنتجات',
              icon: returnProvider.isNoteOnly
                  ? Icons.note_outlined
                  : Icons.inventory_2_outlined,
            ),

            // Product count (if not note only)
            if (!returnProvider.isNoteOnly &&
                returnProvider.selectedProducts.isNotEmpty) ...[
              SizedBox(height: Sizes.height_8),
              _buildSummaryRow(
                context,
                label: 'عدد المنتجات',
                value: '${returnProvider.selectedProducts.length}',
                icon: Icons.shopping_cart_outlined,
              ),
            ],

            Divider(height: Sizes.height_24),

            // Financial summary
            _buildFinancialSummary(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.grey.shade600,
        ),
        SizedBox(width: Sizes.width_8),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialSummary(BuildContext context) {
    final subtotal = returnProvider.getTotal();
    final discount = returnProvider.discount;
    final total = returnProvider.getFinalTotal();

    return Column(
      children: [
        // Subtotal
        _buildFinancialRow(
          context,
          label: 'المجموع الفرعي',
          value: numberFormatter.format(subtotal),
          isSubtotal: true,
        ),

        // Discount (if any)
        if (discount > 0) ...[
          SizedBox(height: Sizes.height_8),
          _buildFinancialRow(
            context,
            label: 'الخصم',
            value: '- ${numberFormatter.format(discount)}',
            isDiscount: true,
          ),
        ],

        SizedBox(height: Sizes.height_8),
        Divider(),
        SizedBox(height: Sizes.height_8),

        // Total
        _buildFinancialRow(
          context,
          label: 'المجموع النهائي',
          value: numberFormatter.format(total),
          isTotal: true,
        ),
      ],
    );
  }

  Widget _buildFinancialRow(
    BuildContext context, {
    required String label,
    required String value,
    bool isSubtotal = false,
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    final theme = Theme.of(context);

    Color? valueColor;
    FontWeight fontWeight = FontWeight.normal;

    if (isTotal) {
      valueColor = theme.primaryColor;
      fontWeight = FontWeight.bold;
    } else if (isDiscount) {
      valueColor = Colors.red.shade600;
    } else if (isSubtotal) {
      fontWeight = FontWeight.w500;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: valueColor,
            fontWeight: fontWeight,
            fontSize: isTotal ? 16 : null,
          ),
        ),
      ],
    );
  }
}
