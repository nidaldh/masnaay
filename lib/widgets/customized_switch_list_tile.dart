import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class CustomizedSwitchListTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final IconData? icon;
  final Function(bool) onChanged;
  final bool enabled;

  const CustomizedSwitchListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.icon,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        side: BorderSide(
          color: colorScheme.outline.withAlpha(20),
        ),
      ),
      child: SwitchListTile(
        title: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: Sizes.iconSize_20,
                color: value && enabled ? colorScheme.primary : Colors.grey,
              ),
              SizedBox(width: Sizes.width_10),
            ],
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: value && enabled
                    ? colorScheme.primary
                    : colorScheme.onSurface,
              ),
            ),
          ],
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: Sizes.textSize_12,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        value: value,
        onChanged: enabled ? onChanged : null,
        activeThumbColor: colorScheme.primary,
        inactiveThumbColor: Colors.grey,
        inactiveTrackColor: Colors.grey[300],
      ),
    );
  }
}
