import 'package:flutter/material.dart';

class DatePresetButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isSelected;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final TextStyle? textStyle;
  final double? borderRadius;
  final bool enabled;

  const DatePresetButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
    this.textStyle,
    this.borderRadius,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color effectiveBackground = backgroundColor ??
        (isSelected
            ? theme.colorScheme.primary.withOpacity(0.12)
            : theme.colorScheme.surfaceContainerHighest);
    final Color effectiveForeground =
        foregroundColor ?? theme.colorScheme.onSurfaceVariant;
    final TextStyle effectiveTextStyle =
        textStyle ?? theme.textTheme.labelLarge!;
    final double effectiveRadius = borderRadius ?? 8.0;
    final EdgeInsetsGeometry effectivePadding =
        padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 8);

    return ElevatedButton(
      onPressed: enabled ? onTap : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: effectiveBackground,
        foregroundColor: effectiveForeground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(effectiveRadius),
        ),
        padding: effectivePadding,
        elevation: 0,
      ),
      child: Text(
        label,
        style: effectiveTextStyle,
      ),
    );
  }
}
