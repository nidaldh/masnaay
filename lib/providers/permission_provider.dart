import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/models/user_model.dart';
import 'package:mahaly/services/permission_service.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/permission_utils.dart'; // Added import

class PermissionProvider extends ChangeNotifier {
  List<String> _permissions = [];
  bool _isLoading = false;
  String? _error;
  UserType? _currentUserType;
  StoreModel? _currentStore;
  bool _isInitialized = false;

  List<String> get permissions => _permissions;

  bool get isLoading => _isLoading;

  String? get error => _error;

  bool get isInitialized => _isInitialized;

  Future<void> initializePermissions(UserModel currentUser) async {
    _currentUserType = currentUser.userType;
    _currentStore = UserManager.store;

    if (_currentUserType == UserType.admin) {
      _permissions = []; // Admins don't need a list; checks are overridden
      _isLoading = false;
      _error = null;
      _isInitialized = true;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    _isInitialized = false;
    notifyListeners(); // Notify listeners that loading has started and old state is cleared
    try {
      final rawPermissions = await PermissionService.getUserPermissions();
      final filteredPermissions = <String>[];
      for (final permissionKey in rawPermissions) {
        // Use the new utility function
        if (PermissionUtils.isPermissionKeyAllowedByStoreFeatures(
            permissionKey, _currentStore)) {
          filteredPermissions.add(permissionKey);
        }
      }
      _permissions = filteredPermissions;
      _isLoading = false;
      _isInitialized = true; // Set true on success
    } catch (e) {
      _error = 'Failed to load permissions: ${e.toString()}';
      _isLoading = false;
      _isInitialized = true; // Still initialized, but in an error state
    }
    // Notify listeners about the final state (loaded or error)
    notifyListeners();
  }

  bool hasPermission(String permissionKey) {
    if (!_isInitialized) {
      return false;
    }
    if (_currentUserType == UserType.admin) {
      return true;
    }
    // The _permissions list is now pre-filtered by store features
    return _permissions.contains(permissionKey);
  }

  bool hasAllPermissions(List<String> permissionKeys) {
    if (!_isInitialized) {
      return false;
    }
    if (_currentUserType == UserType.admin) {
      return true;
    }
    if (permissionKeys.isEmpty) {
      return true;
    }
    for (final key in permissionKeys) {
      // The _permissions list is now pre-filtered by store features
      if (!_permissions.contains(key)) {
        return false;
      }
    }
    return true;
  }

  bool hasAnyPermission(List<String> permissionKeys) {
    if (!_isInitialized) {
      return false;
    }
    if (_currentUserType == UserType.admin) {
      return true;
    }
    if (permissionKeys.isEmpty) {
      return false; // No permission can be matched
    }
    for (final key in permissionKeys) {
      // The _permissions list is now pre-filtered by store features
      if (_permissions.contains(key)) {
        return true;
      }
    }
    return false;
  }

  void clearPermissions() {
    _permissions = [];
    _error = null;
    _isLoading = false;
    _currentUserType = null;
    _currentStore = null;
    _isInitialized = false;
    notifyListeners();
  }
}
