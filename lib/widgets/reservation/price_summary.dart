import 'package:flutter/material.dart';
import '../../utils/sizes.dart';

class PriceSummary extends StatelessWidget {
  final double totalPrice;

  const PriceSummary({
    super.key,
    required this.totalPrice,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.horizontal_16,
        vertical: Sizes.vertical_12,
      ),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(
          color: colorScheme.secondary.withOpacity(0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'إجمالي سعر الحجز:',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${totalPrice.toStringAsFixed(2)}',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
