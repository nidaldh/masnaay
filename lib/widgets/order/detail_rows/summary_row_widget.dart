import 'package:flutter/material.dart';

/// A reusable summary row widget for displaying financial information.
///
/// This widget provides consistent styling for displaying
/// summary information like totals, discounts, etc.
class SummaryRowWidget extends StatelessWidget {
  /// The label text to display
  final String label;

  /// The value text to display
  final String value;

  /// The color for the value text
  final Color valueColor;

  /// Whether to make the text bold (defaults to false)
  final bool isBold;

  /// Custom text style for the entire row
  final TextStyle? textStyle;

  /// The vertical padding for the row (defaults to 4)
  final double verticalPadding;

  const SummaryRowWidget({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    this.isBold = false,
    this.textStyle,
    this.verticalPadding = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textStyle ??
                Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                    ),
          ),
          Text(
            value,
            style: textStyle ??
                Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                      color: valueColor,
                    ),
          ),
        ],
      ),
    );
  }
}
