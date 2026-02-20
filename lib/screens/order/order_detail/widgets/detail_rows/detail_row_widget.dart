import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// A reusable detail row widget for displaying key-value pairs.
///
/// This widget provides consistent styling for displaying
/// information in a label-value format with optional trailing widgets.
class DetailRowWidget extends StatelessWidget {
  /// The label text to display
  final String label;

  /// The value text to display
  final String value;

  /// The color scheme to use (defaults to current theme)
  final ColorScheme? colorScheme;

  /// The color for the value text (defaults to primary color)
  final Color? valueColor;

  /// Optional trailing widget to display after the value
  final Widget? trailing;

  /// Custom text style for the value
  final TextStyle? valueTextStyle;

  /// Custom text style for the label
  final TextStyle? labelTextStyle;

  /// The vertical padding for the row (defaults to 8)
  final double verticalPadding;

  /// Whether to make the value text bold (defaults to true)
  final bool isValueBold;

  const DetailRowWidget({
    super.key,
    required this.label,
    required this.value,
    this.colorScheme,
    this.valueColor,
    this.trailing,
    this.valueTextStyle,
    this.labelTextStyle,
    this.verticalPadding = 8.0,
    this.isValueBold = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColorScheme = colorScheme ?? Theme.of(context).colorScheme;
    final effectiveValueColor = valueColor ?? effectiveColorScheme.primary;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: labelTextStyle ??
                Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: valueTextStyle ??
                        Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: isValueBold
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: effectiveValueColor,
                            ),
                  ),
                ),
                if (trailing != null) ...[
                  SizedBox(width: Sizes.width_5),
                  trailing!,
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}
