import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// Displays a loading indicator styled for confirmation buttons
///
/// Uses theme colors and standardized sizing from the Sizes class
class ConfirmLoadingIndicator extends StatelessWidget {
  /// Optional color override for the loading indicator
  final Color? color;

  const ConfirmLoadingIndicator({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: Sizes.iconSize_20,
      height: Sizes.iconSize_20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          color ?? theme.colorScheme.onPrimary,
        ),
      ),
    );
  }
}
