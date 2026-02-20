import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';

/// A reusable error state widget with retry functionality.
///
/// This widget provides a consistent error display across the app
/// with an icon, message, and retry button.
class ErrorStateWidget extends StatelessWidget {
  /// The error message to display
  final String message;

  /// The icon to display (defaults to error_outline)
  final IconData? icon;

  /// The size of the icon (defaults to 65)
  final double? iconSize;

  /// The callback function when retry is pressed
  final VoidCallback? onRetry;

  /// The text for the retry button (defaults to localized retry text)
  final String? retryText;

  /// Whether to show the retry button (defaults to true)
  final bool showRetryButton;

  const ErrorStateWidget({
    super.key,
    required this.message,
    this.icon,
    this.iconSize,
    this.onRetry,
    this.retryText,
    this.showRetryButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon ?? Icons.error_outline,
            size: iconSize ?? Sizes.iconSize_65,
            color: colorScheme.error,
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            message,
            style: textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface.withAlpha(70),
            ),
            textAlign: TextAlign.center,
          ),
          if (showRetryButton && onRetry != null) ...[
            SizedBox(height: Sizes.height_25),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh),
              label: Text(retryText ?? 'retryButton'.tr()),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_16,
                  vertical: Sizes.paddingAll_12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
