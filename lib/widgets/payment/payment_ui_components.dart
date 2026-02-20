import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';

/// Section card with consistent styling and animation
class SectionCard extends StatelessWidget {
  final Widget child;
  final Color? color;

  const SectionCard({
    super.key,
    required this.child,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: color ?? theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      elevation: 2,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: child,
      ),
    );
  }
}

/// Section header with consistent styling and optional icon
class SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final ThemeData theme;

  const SectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 24,
          color: theme.primaryColor,
        ),
        SizedBox(width: Sizes.paddingAll_10),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.primaryColorDark,
          ),
        ),
      ],
    );
  }
}

/// Empty state widget for when there's no data to show
Widget buildEmptyStateWidget({
  required IconData icon,
  required String message,
  required ThemeData theme,
}) {
  return Center(
      child: Padding(
    padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 48,
          color: theme.primaryColorDark.withAlpha(30),
        ),
        SizedBox(height: Sizes.paddingAll_10),
        Text(
          message,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.primaryColorDark.withAlpha(50),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  ));
}

/// Badge displaying check amount with proper formatting
Widget buildCheckAmountBadge({
  required num amount,
  required ThemeData theme,
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: Sizes.paddingAll_10,
      vertical: Sizes.paddingAll_5,
    ),
    decoration: BoxDecoration(
      color: theme.colorScheme.secondary.withAlpha(10),
      borderRadius: BorderRadius.circular(Sizes.radius_10),
      border: Border.all(
        color: theme.colorScheme.secondary.withAlpha(30),
        width: 1,
      ),
    ),
    child: Text(
      numberFormatter.format(amount),
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.secondary,
      ),
    ),
  );
}

/// Builds a styled submit button for payment screens
Widget buildSubmitButton({
  required ThemeData theme,
  required BuildContext context,
  required VoidCallback onSubmit,
  required String label,
  double? height,
  IconData icon = Icons.check_circle,
}) {
  return ElevatedButton.icon(
    onPressed: onSubmit,
    icon: Icon(icon, size: Sizes.iconSize_25),
    label: Text(
      label,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: theme.colorScheme.secondary,
      foregroundColor: Colors.white,
      minimumSize: Size(double.infinity, height ?? Sizes.height_50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      elevation: 4,
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
    ),
  );
}
