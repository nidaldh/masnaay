import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// Utilities class for shared widget methods used across order summary components
class OrderSummaryUtils {
  /// Build a consistent section header with icon and title
  static Widget buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          size: Sizes.iconSize_14,
          color: theme.colorScheme.primary,
        ),
        SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Build a summary item row with label and value
  static Widget buildSummaryItem(
    BuildContext context,
    String label,
    String value, {
    bool isTotal = false,
    bool isDiscount = false,
  }) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)
                : textTheme.bodyMedium,
          ),
          Text(
            isDiscount ? '$value-' : value,
            style: (isTotal
                    ? textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)
                    : textTheme.bodyMedium)
                ?.copyWith(
              color: isDiscount
                  ? Colors.red
                  : isTotal
                      ? theme.colorScheme.primary
                      : null,
            ),
          ),
        ],
      ),
    );
  }

  /// Build an error message container
  static Widget buildErrorMessage(BuildContext context, String? errorMessages) {
    if (errorMessages == null) return SizedBox.shrink();

    return Container(
      margin: EdgeInsets.only(top: Sizes.height_16),
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: Colors.red.withAlpha(10),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: Colors.red.withAlpha(30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 24,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              errorMessages,
              style: TextStyle(
                color: Colors.red.shade800,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Get section container decoration
  static BoxDecoration getSectionDecoration() {
    return BoxDecoration(
      color: Colors.grey.withAlpha(5),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
    );
  }
}
