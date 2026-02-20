import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import '../utils/confirm_sheet_styles.dart';

/// Error message display widget for the confirm bottom sheet
///
/// Shows error messages with appropriate styling and iconography
/// following Material Design guidelines
class ErrorDisplay extends StatelessWidget {
  /// Error message to display
  final String error;

  const ErrorDisplay({
    super.key,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    if (error.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.height_10),
      decoration: ConfirmSheetStyles.errorDecoration(),
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_12,
        vertical: Sizes.paddingAll_8,
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red,
            size: Sizes.iconSize_20,
          ),
          SizedBox(width: Sizes.width_8),
          Expanded(
            child: Text(
              error,
              style: ConfirmSheetStyles.errorTextStyle(context),
            ),
          ),
        ],
      ),
    );
  }
}
