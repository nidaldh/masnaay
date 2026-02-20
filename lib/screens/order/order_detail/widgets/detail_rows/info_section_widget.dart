import 'package:flutter/material.dart';

/// A reusable info section widget for grouping related information.
///
/// This widget provides a consistent way to group related
/// information with a title and children widgets.
class InfoSectionWidget extends StatelessWidget {
  /// The title for the section
  final String title;

  /// The children widgets to display in the section
  final List<Widget> children;

  /// The color for the title text (defaults to grey[700])
  final Color? titleColor;

  /// Custom text style for the title
  final TextStyle? titleTextStyle;

  /// The spacing between title and children (defaults to 10)
  final double spacing;

  const InfoSectionWidget({
    super.key,
    required this.title,
    required this.children,
    this.titleColor,
    this.titleTextStyle,
    this.spacing = 10.0,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTitleColor = titleColor ?? Colors.grey[700];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: titleTextStyle ??
              Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: effectiveTitleColor,
                  ),
        ),
        SizedBox(height: spacing),
        ...children,
      ],
    );
  }
}
