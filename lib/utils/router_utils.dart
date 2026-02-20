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
    if (currentLocation != '/login' && currentLocation != '/') {
      return '/login';
    }

    return null; // Already on login or splash, allow.
  }

  if (!permissionProvider.isInitialized) {
    if (currentLocation != '/') {
      return '/';
    }

    return null;
  }

  if (currentLocation == '/') {
    return '/home';
  }

  if (currentLocation == '/login') {
    return '/home';
  }

  if (permissionProvider.error != null) {
    if (currentLocation != '/access-denied' && currentLocation != '/') {
      return '/access-denied';
    }

    return null;
  }

  if (requiredPermissionsAllOf != null && requiredPermissionsAllOf.isNotEmpty) {
    if (!permissionProvider.hasAllPermissions(requiredPermissionsAllOf)) {
      if (currentLocation != '/access-denied') {
        return '/access-denied';
      }
      return null;
    }
  }

  // 5. "One Of" Permissions Check (for route-specific redirects)
  if (requiredPermissionsOneOf != null && requiredPermissionsOneOf.isNotEmpty) {
    if (!permissionProvider.hasAnyPermission(requiredPermissionsOneOf)) {
      if (currentLocation != '/access-denied') {
        return '/access-denied';
      }
      return null;
    }
  }

  return null; // Allow access
}
