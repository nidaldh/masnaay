import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// Provides centralized styles for confirmation buttons
///
/// Follows UI rules by using Theme.textTheme and Sizes class for all dimensions
class ConfirmButtonStyles {
  /// Returns the primary button style for confirmation buttons
  ///
  /// [context]: Build context for theme access
  /// [compactLayout]: Whether to use compact padding
  static ButtonStyle primaryStyle(BuildContext context, bool compactLayout) {
    return ElevatedButton.styleFrom(
      padding: EdgeInsets.symmetric(
        vertical: compactLayout ? Sizes.paddingAll_12 : Sizes.paddingAll_16,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
    );
  }

  /// Returns the text style for confirmation button text
  ///
  /// Uses theme's titleMedium and only overrides color and fontWeight
  /// as per UI rules
  static TextStyle? textStyle(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.titleMedium?.copyWith(
      color: theme.colorScheme.onPrimary,
      fontWeight: FontWeight.bold,
    );
  }
}
