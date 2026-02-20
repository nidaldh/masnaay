import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:provider/provider.dart';
import '../auth_provider.dart';
import '../providers/permission_provider.dart';

String? redirectIfUnauthenticatedOrMissingPermission(
  BuildContext context,
  GoRouterState state, {
  List<String>? requiredPermissionsAllOf,
  List<String>? requiredPermissionsOneOf,
  bool isAdmin = false,
}) {
  final authProvider = context.read<AuthProvider>();
  final permissionProvider = context.read<PermissionProvider>();
  final String currentLocation = state.uri.toString();

  if (AppPaths.publicRoutes.contains(currentLocation)) {
    return null;
  }

  if (!authProvider.isLoggedIn) {
    if (currentLocation != AppPaths.login && currentLocation != AppPaths.splash) {
      return AppPaths.login;
    }

    return null; // Already on login or splash, allow.
  }

  if (!permissionProvider.isInitialized) {
    if (currentLocation != AppPaths.splash) {
      return AppPaths.splash;
    }

    return null;
  }

  if (currentLocation == AppPaths.splash) {
    return AppPaths.home;
  }

  if (currentLocation == AppPaths.login) {
    return AppPaths.home;
  }

  if (permissionProvider.error != null) {
    if (currentLocation != AppPaths.accessDenied && currentLocation != AppPaths.splash) {
      return AppPaths.accessDenied;
    }

    return null;
  }

  if (requiredPermissionsAllOf != null && requiredPermissionsAllOf.isNotEmpty) {
    if (!permissionProvider.hasAllPermissions(requiredPermissionsAllOf)) {
      if (currentLocation != AppPaths.accessDenied) {
        return AppPaths.accessDenied;
      }
      return null;
    }
  }

  // 5. "One Of" Permissions Check (for route-specific redirects)
  if (requiredPermissionsOneOf != null && requiredPermissionsOneOf.isNotEmpty) {
    if (!permissionProvider.hasAnyPermission(requiredPermissionsOneOf)) {
      if (currentLocation != AppPaths.accessDenied) {
        return AppPaths.accessDenied;
      }
      return null;
    }
  }

  return null; // Allow access
}
