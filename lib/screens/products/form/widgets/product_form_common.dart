import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductFormCommon {
  /// Builds a submit button with loading state
  static Widget buildSubmitButton({
    required bool isSubmitting,
    required VoidCallback? onPressed,
    required String buttonText,
    required IconData icon,
    required Color backgroundColor,
    required Color foregroundColor,
    double? width,
    double iconSize = 20.0,
    EdgeInsets? padding,
  }) {
    return SizedBox(
      width: width,
      child: ElevatedButton.icon(
        icon: isSubmitting
            ? SizedBox(
                width: iconSize,
                height: iconSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                ),
              )
            : Icon(icon, size: iconSize),
        label: Text(isSubmitting ? 'savingProduct'.tr() : buttonText),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: Sizes.elevation_2,
          padding: padding ??
              EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_16,
                horizontal: Sizes.paddingAll_20,
              ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
        ),
        onPressed: isSubmitting ? null : onPressed,
      ),
    );
  }

  /// Builds submit buttons for new product form (both buttons)
  static Widget buildNewProductSubmitButtons({
    required bool isSubmitting,
    required VoidCallback? onSave,
    required VoidCallback? onSaveAndAddNew,
    required ColorScheme colorScheme,
    bool isDesktop = false,
  }) {
    if (isDesktop) {
      return Row(
        children: [
          buildSubmitButton(
            isSubmitting: isSubmitting,
            onPressed: onSave,
            buttonText: 'saveProduct'.tr(),
            icon: Icons.save_outlined,
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            iconSize: Sizes.iconSize_22,
          ),
          SizedBox(width: Sizes.width_12),
          buildSubmitButton(
            isSubmitting: isSubmitting,
            onPressed: onSaveAndAddNew,
            buttonText: 'saveAndAddNew'.tr(),
            icon: Icons.save_alt_outlined,
            backgroundColor: colorScheme.secondary,
            foregroundColor: colorScheme.onSecondary,
            iconSize: Sizes.iconSize_22,
          ),
        ],
      );
    } else {
      return Column(
        children: [
          buildSubmitButton(
            isSubmitting: isSubmitting,
            onPressed: onSave,
            buttonText: 'saveProduct'.tr(),
            icon: Icons.save_outlined,
            backgroundColor: colorScheme.primary,
            foregroundColor: Colors.white,
            width: double.infinity,
          ),
          SizedBox(height: Sizes.height_12),
          buildSubmitButton(
            isSubmitting: isSubmitting,
            onPressed: onSaveAndAddNew,
            buttonText: 'saveAndAddNew'.tr(),
            icon: Icons.save_alt_outlined,
            backgroundColor: colorScheme.secondary,
            foregroundColor: colorScheme.onSecondary,
            width: double.infinity,
          ),
        ],
      );
    }
  }

  /// Builds submit button for edit product form (single button)
  static Widget buildEditProductSubmitButton({
    required bool isSubmitting,
    required VoidCallback? onSave,
    required ColorScheme colorScheme,
    bool isDesktop = false,
  }) {
    return buildSubmitButton(
      isSubmitting: isSubmitting,
      onPressed: onSave,
      buttonText: 'saveProduct'.tr(),
      icon: Icons.save_outlined,
      backgroundColor: colorScheme.primary,
      foregroundColor: isDesktop ? colorScheme.onPrimary : Colors.white,
      iconSize: isDesktop ? Sizes.iconSize_22 : Sizes.iconSize_20,
      width: isDesktop ? null : double.infinity,
    );
  }

  /// Builds section header with consistent styling
  static Widget buildSectionHeader({
    required BuildContext context,
    required String title,
    required ColorScheme colorScheme,
    IconData? icon,
    bool isDesktop = false,
  }) {
    final textStyle = isDesktop
        ? Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            )
        : Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            );

    final content = Row(
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: isDesktop ? Sizes.iconSize_22 : Sizes.iconSize_20,
            color: colorScheme.primary,
          ),
          SizedBox(width: Sizes.width_8),
        ],
        Text(title, style: textStyle),
      ],
    );

    if (isDesktop) {
      return content;
    } else {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
        child: content,
      );
    }
  }

  /// Builds a card with consistent styling
  static Widget buildCard({
    required Widget child,
    required ColorScheme colorScheme,
    EdgeInsets? margin,
    EdgeInsets? padding,
    bool isDesktop = false,
  }) {
    return Card(
      elevation: Sizes.elevation_1,
      margin: margin ?? (isDesktop ? EdgeInsets.zero : null),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
            isDesktop ? Sizes.radius_12 : Sizes.radius_10),
        side: BorderSide(color: colorScheme.outlineVariant.withAlpha(20)),
      ),
      child: Padding(
        padding: padding ??
            EdgeInsets.all(
                isDesktop ? Sizes.paddingAll_20 : Sizes.paddingAll_16),
        child: child,
      ),
    );
  }

  /// Builds a switch list tile with consistent styling
  static Widget buildSwitchListTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required ColorScheme colorScheme,
    required IconData icon,
    bool isDesktop = false,
  }) {
    final titleWidget = Row(
      children: [
        Icon(
          icon,
          size: isDesktop ? Sizes.iconSize_20 : Sizes.iconSize_18,
          color: value ? colorScheme.primary : Colors.grey,
        ),
        SizedBox(width: Sizes.width_10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: value ? colorScheme.primary : colorScheme.onSurface,
              ),
        ),
      ],
    );

    final subtitleWidget = Text(
      subtitle,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
    );

    if (isDesktop) {
      return SwitchListTile(
        title: titleWidget,
        subtitle: subtitleWidget,
        value: value,
        activeThumbColor: colorScheme.primary,
        inactiveThumbColor: Colors.grey,
        inactiveTrackColor: Colors.grey[300],
        onChanged: onChanged,
      );
    } else {
      return SwitchListTile(
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        subtitle: Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        value: value,
        activeThumbColor: colorScheme.primary,
        inactiveTrackColor: Colors.grey[300],
        contentPadding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
        onChanged: onChanged,
      );
    }
  }
}
