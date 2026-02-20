import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class VisitSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final String hintText;
  final bool enabled;

  const VisitSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hintText,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      enabled: enabled,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        prefixIcon: Icon(
          Icons.search,
          color: colors.onSurfaceVariant,
          size: Sizes.iconSize_20,
        ),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: Icon(
                  Icons.clear,
                  color: colors.onSurfaceVariant,
                  size: Sizes.iconSize_20,
                ),
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          borderSide: BorderSide(
            color: colors.outline.withOpacity(0.5),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          borderSide: BorderSide(
            color: colors.outline.withOpacity(0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          borderSide: BorderSide(
            color: colors.primary,
            width: 2.0,
          ),
        ),
        filled: true,
        fillColor: colors.surface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16,
          vertical: Sizes.paddingAll_12,
        ),
      ),
      style: theme.textTheme.bodyMedium,
    );
  }
}
