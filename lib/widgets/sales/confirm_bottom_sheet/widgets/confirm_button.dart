import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'confirm_loading_indicator.dart';
import 'confirm_button_styles.dart';

/// A confirmation button with loading state support
///
/// Follows UI rules by using localization, theme-based styling, and modular components.
///
/// Example usage:
/// ```dart
/// ConfirmButton(
///   onConfirm: () => handleConfirm(),
///   isLoading: isProcessing,
///   confirmButtonTextKey: 'confirm', // Localization key
///   compactLayout: false,
/// )
/// ```
class ConfirmButton extends StatelessWidget {
  /// Callback function executed when button is pressed
  final VoidCallback onConfirm;

  /// Whether the button is in loading state
  final bool isLoading;

  /// Localization key for the button text (must exist in translation files)
  final String confirmButtonTextKey;

  /// Whether to use compact layout with reduced padding
  final bool compactLayout;

  const ConfirmButton({
    super.key,
    required this.onConfirm,
    required this.isLoading,
    required this.confirmButtonTextKey,
    required this.compactLayout,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onConfirm,
        style: ConfirmButtonStyles.primaryStyle(context, compactLayout),
        child: isLoading
            ? const ConfirmLoadingIndicator()
            : Text(
                confirmButtonTextKey
                    .tr(), // Localized text using easy_localization
                style: ConfirmButtonStyles.textStyle(context),
              ),
      ),
    );
  }
}
