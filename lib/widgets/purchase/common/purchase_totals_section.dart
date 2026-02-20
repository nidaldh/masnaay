import 'package:flutter/material.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseTotalsSection extends StatelessWidget {
  final PurchaseProvider provider;
  final bool isCard;
  final bool isCompact;

  const PurchaseTotalsSection({
    super.key,
    required this.provider,
    this.isCard = true,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtotal = provider.getTotal();
    final discount = provider.discount;
    final finalTotal = provider.getFinalTotal();

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isCompact) ...[
          Text(
            'invoiceSummary'.tr(),
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: Sizes.height_8),
        ],
        _buildTotalRow(
          'purchaseSubtotal'.tr(),
          numberFormatter.format(subtotal),
          theme,
        ),
        Divider(),
        _buildTotalRow(
          'discount'.tr(),
          '- ${numberFormatter.format(discount)}',
          theme,
          color: Colors.orange.shade700,
        ),
        Divider(),
        _buildTotalRow(
          'finalTotal'.tr(),
          numberFormatter.format(finalTotal),
          theme,
          isBold: true,
          color: theme.colorScheme.primary,
        ),
      ],
    );

    if (isCard) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: content,
        ),
      );
    }

    return content;
  }

  Widget _buildTotalRow(
    String label,
    String value,
    ThemeData theme, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? theme.textTheme.bodyLarge?.color,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }
}
