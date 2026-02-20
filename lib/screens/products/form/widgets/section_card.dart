import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// Reusable card section with title, icon, and content
/// Provides consistent styling for form sections
class SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final bool isDesktop;
  final EdgeInsets? margin;
  final EdgeInsets? padding;

  const SectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.isDesktop = false,
    this.margin,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: Sizes.elevation_2,
      margin: margin ??
          (isDesktop
              ? EdgeInsets.zero
              : EdgeInsets.symmetric(vertical: Sizes.paddingAll_8)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: BorderSide(color: colorScheme.outlineVariant.withAlpha(50)),
      ),
      child: Padding(
        padding: padding ??
            EdgeInsets.all(
                isDesktop ? Sizes.paddingAll_20 : Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section header with icon and title
            Row(
              children: [
                Icon(
                  icon,
                  size: isDesktop ? Sizes.iconSize_24 : Sizes.iconSize_22,
                  color: colorScheme.primary,
                ),
                SizedBox(width: Sizes.width_10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            // Section content
            child,
          ],
        ),
      ),
    );
  }
}
