import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/permission_provider.dart';
// AppPermissions constants will be passed to it, not used directly inside.
// import '../../../const/app_permissions.dart';

enum PermissionCheckMode {
  hasPermission, // For a single permission
  hasAllOf, // All permissions in a list are required (AND)
  hasAnyOf, // Any permission in a list is required (OR)
}

class ProtectedWidget extends StatelessWidget {
  final Widget child;
  final Widget? replacement;
  final String? permissionKey;
  final List<String>? permissionKeys;
  final PermissionCheckMode checkMode;

  const ProtectedWidget({
    super.key,
    required this.child,
    this.replacement,
    this.permissionKey,
    this.permissionKeys,
    this.checkMode = PermissionCheckMode.hasPermission,
  })  : assert(
            (checkMode == PermissionCheckMode.hasPermission &&
                    permissionKey != null) ||
                (checkMode != PermissionCheckMode.hasPermission &&
                    permissionKeys != null),
            "Provide permissionKey for hasPermission mode, or permissionKeys for hasAllOf/hasAnyOf modes.");

  @override
  Widget build(BuildContext context) {
    final permissionProvider = context.watch<PermissionProvider>();

    if (!permissionProvider.isInitialized) {
      return replacement ?? const SizedBox.shrink();
    }

    bool canShow = false;

    switch (checkMode) {
      case PermissionCheckMode.hasPermission:
        canShow = permissionProvider.hasPermission(permissionKey!);
        break;
      case PermissionCheckMode.hasAllOf:
        canShow = permissionProvider.hasAllPermissions(permissionKeys!);
        break;
      case PermissionCheckMode.hasAnyOf:
        canShow = permissionProvider.hasAnyPermission(permissionKeys!);
        break;
    }

    if (canShow) {
      return child;
    } else {
      return replacement ?? const SizedBox.shrink();
    }
  }
}
