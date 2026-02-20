import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// A reusable decorated card widget with consistent styling.
///
/// This widget provides a consistent card appearance across the app
/// with shadows, rounded corners, and customizable padding.
class DecoratedCard extends StatelessWidget {
  /// The content to display inside the card
  final List<Widget> children;

  /// The padding inside the card (defaults to 16)
  final EdgeInsetsGeometry? padding;

  /// The border radius of the card (defaults to 15)
  final double borderRadius;

  /// The background color of the card (defaults to white)
  final Color? backgroundColor;

  /// Whether to show shadow (defaults to true)
  final bool showShadow;

  /// The shadow color (defaults to black with 5% opacity)
  final Color? shadowColor;

  /// The blur radius of the shadow (defaults to 10)
  final double blurRadius;

  /// The offset of the shadow (defaults to 2,2)
  final Offset? offset;

  const DecoratedCard({
    super.key,
    required this.children,
    this.padding,
    this.borderRadius = 15.0,
    this.backgroundColor,
    this.showShadow = true,
    this.shadowColor,
    this.blurRadius = 10.0,
    this.offset,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final effectiveBackgroundColor = backgroundColor ?? Colors.white;
    final effectiveShadowColor = shadowColor ?? Colors.black.withAlpha(5);
    final effectiveOffset = offset ?? const Offset(2, 2);

    return Container(
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: effectiveShadowColor,
                  blurRadius: blurRadius,
                  offset: effectiveOffset,
                ),
              ]
            : null,
      ),
      padding: padding ?? EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
