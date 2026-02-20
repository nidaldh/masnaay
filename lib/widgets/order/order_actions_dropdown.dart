import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';

/// A reusable dropdown menu for order actions.
///
/// This widget provides a consistent actions menu for orders
/// with edit, share, and delete options.
class OrderActionsDropdown extends StatelessWidget {
  /// Callback when edit action is selected
  final VoidCallback? onEdit;

  /// Callback when share action is selected
  final VoidCallback? onShare;

  /// Callback when delete action is selected
  final VoidCallback? onDelete;

  /// Whether the edit action should be enabled
  final bool enableEdit;

  /// Whether the share action should be enabled
  final bool enableShare;

  /// Whether the delete action should be enabled
  final bool enableDelete;

  /// The icon color for the dropdown button
  final Color? iconColor;

  const OrderActionsDropdown({
    super.key,
    this.onEdit,
    this.onShare,
    this.onDelete,
    this.enableEdit = true,
    this.enableShare = true,
    this.enableDelete = true,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final effectiveIconColor = iconColor ?? Colors.white;

    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: effectiveIconColor),
      onSelected: (value) {
        switch (value) {
          case 'edit':
            if (enableEdit && onEdit != null) onEdit!();
            break;
          case 'share':
            if (enableShare && onShare != null) onShare!();
            break;
          case 'delete':
            if (enableDelete && onDelete != null) onDelete!();
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        if (enableEdit)
          PopupMenuItem<String>(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit, color: colorScheme.primary),
                SizedBox(width: Sizes.width_8),
                Text('orderEditButton'.tr()),
              ],
            ),
          ),
        if (enableShare)
          PopupMenuItem<String>(
            value: 'share',
            child: Row(
              children: [
                Icon(Icons.share, color: colorScheme.secondary),
                SizedBox(width: Sizes.width_8),
                Text('orderShareButton'.tr()),
              ],
            ),
          ),
        if (enableDelete)
          PopupMenuItem<String>(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete, color: Colors.red),
                SizedBox(width: Sizes.width_8),
                Text('orderDeleteButton'.tr()),
              ],
            ),
          ),
      ],
    );
  }
}
