import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// Shared styling constants and utilities for ConfirmBottomSheet components
///
/// Provides centralized styling that follows UI rules using Theme.textTheme
/// and Sizes class for all dimensions
class ConfirmSheetStyles {
  /// Returns the container decoration for the bottom sheet
  static BoxDecoration sheetDecoration(BuildContext context) {
    final theme = Theme.of(context);
    return BoxDecoration(
      color: theme.scaffoldBackgroundColor,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(Sizes.radius_20),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(10),
          blurRadius: Sizes.blurRadius_10,
          spreadRadius: Sizes.size_1,
        ),
      ],
    );
  }

  /// Returns the handle indicator decoration
  static BoxDecoration handleDecoration() {
    return BoxDecoration(
      color: Colors.grey.withAlpha(30),
      borderRadius: BorderRadius.circular(Sizes.radius_10),
    );
  }

  /// Returns card decoration for payment summary cards
  static BoxDecoration cardDecoration(BuildContext context) {
    final theme = Theme.of(context);
    return BoxDecoration(
      color: theme.primaryColor.withAlpha(10),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
    );
  }

  /// Returns error container decoration
  static BoxDecoration errorDecoration() {
    return BoxDecoration(
      color: Colors.red.withAlpha(10),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
      border: Border.all(color: Colors.red.withAlpha(50)),
    );
  }

  /// Returns success/credit container decoration
  static BoxDecoration successDecoration() {
    return BoxDecoration(
      color: Colors.green.withAlpha(10),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
      border: Border.all(color: Colors.green.withAlpha(30)),
    );
  }

  /// Returns warning container decoration
  static BoxDecoration warningDecoration() {
    return BoxDecoration(
      color: Colors.orange.withAlpha(10),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
      border: Border.all(color: Colors.orange.withAlpha(30)),
    );
  }

  /// Returns payment options container decoration
  static BoxDecoration paymentOptionsDecoration(BuildContext context) {
    final theme = Theme.of(context);
    return BoxDecoration(
      border: Border.all(color: Colors.grey.withAlpha(30)),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
    );
  }

  /// Returns remaining amount container decoration based on amount value
  static BoxDecoration remainingAmountDecoration(num remainingAmount) {
    return BoxDecoration(
      color: remainingAmount < 0
          ? Colors.red.withAlpha(11)
          : Colors.green.withAlpha(11),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
    );
  }

  /// Returns title text style for section headers
  static TextStyle? sectionTitleStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        );
  }

  /// Returns subtitle text style for cards
  static TextStyle? cardSubtitleStyle(
      BuildContext context, bool compactLayout) {
    return Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: compactLayout ? Sizes.textSize_12 : Sizes.textSize_14,
        );
  }

  /// Returns main text style for card values
  static TextStyle? cardValueStyle(BuildContext context, bool compactLayout) {
    final theme = Theme.of(context);
    return theme.textTheme.bodyMedium?.copyWith(
      fontSize: compactLayout ? Sizes.textSize_14 : Sizes.textSize_16,
      fontWeight: FontWeight.bold,
      color: theme.primaryColor,
    );
  }

  /// Returns error text style
  static TextStyle? errorTextStyle(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.red,
          fontSize: Sizes.textSize_12,
        );
  }

  /// Returns warning text style
  static TextStyle? warningTextStyle(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.orange,
          fontSize: Sizes.textSize_12,
        );
  }

  /// Returns success text style
  static TextStyle? successTextStyle(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.green.shade800,
          fontWeight: FontWeight.bold,
          fontSize: Sizes.textSize_14,
        );
  }
}
