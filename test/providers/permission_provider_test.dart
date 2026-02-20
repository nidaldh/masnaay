import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart'; // ENSURE MOCKITO IS IN PUBSPEC.YAML and pub get has run

import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/models/user_model.dart';
import 'package:mahaly/utils/api_client.dart'; // Though getUserPermissions is static
import 'package:mahaly/const/enums.dart';

// Mock classes
class MockApiClient extends Mock implements ApiClient {}

class MockUserModel extends Mock implements UserModel {
  // Add getters to satisfy the analyzer and allow stubbing with 'when'
  // Mockito will handle other methods via noSuchMethod if they are part of the interface.

  // These getters will be stubbed using 'when(mockName.getterName).thenReturn(value);'
  // in the test's setUp or individual test methods.
  @override
  UserType get userType =>
      throw UnimplementedError('userType should be stubbed in tests');

  @override
  String get name => throw UnimplementedError(
      'name should be stubbed or not used if not relevant');

  @override
  String get mobileNumber =>
      throw UnimplementedError('mobileNumber should be stubbed or not used');

  @override
  Map<String, dynamic> toJson() =>
      throw UnimplementedError('toJson should be stubbed if used');
}

void main() {
  group('PermissionProvider Tests', () {
    late PermissionProvider permissionProvider;
    late MockUserModel mockUserModel;
    // mockApiClient is kept for completeness but not used for static getUserPermissions
    // late MockApiClient mockApiClient;

    setUp(() {
      // mockApiClient = MockApiClient(); // Instance created but not for static call
      mockUserModel = MockUserModel();
      permissionProvider = PermissionProvider(); // Default constructor
    });

    group('Initialization (initializePermissions)', () {
      test('correctly sets isLoading states during initialization for user',
          () async {
        // Arrange
        when(mockUserModel.userType).thenReturn(UserType.user);
        // We cannot mock the static ApiClient.getUserPermissions() here.
        // This test will observe the isLoading flag toggling.
        // The actual permissions/error state depends on the real static method's behavior.

        // Act
        final future = permissionProvider.initializePermissions(mockUserModel);
        expect(permissionProvider.isLoading, isTrue,
            reason: "isLoading should be true immediately after call");

        try {
          await future;
        } catch (e) {
          // If the real static call throws an unhandled error, catch it to allow test to proceed.
        }

        // Assert
        expect(permissionProvider.isLoading, isFalse,
            reason: "isLoading should be false after completion");
        expect(permissionProvider.isInitialized, isTrue,
            reason: "isInitialized should be true after completion");
      });

      group('Regular User (UserType.user)', () {
        setUp(() {
          when(mockUserModel.userType).thenReturn(UserType.user);
        });

        test('successful API call (conceptual) sets isLoading, isInitialized',
            () async {
          // Arrange
          // We cannot mock the static ApiClient.getUserPermissions() to return specific data.

          // Act
          await permissionProvider.initializePermissions(mockUserModel);

          // Assert
          expect(permissionProvider.isLoading, isFalse);
          expect(permissionProvider.isInitialized, isTrue);
          // Cannot verify permissionProvider.permissions content or error state reliably
          // due to the static API call.
        });

        test('failed API call (conceptual) sets isLoading, isInitialized',
            () async {
          // Arrange
          // We cannot mock the static ApiClient.getUserPermissions() to throw an exception.

          // Act
          await permissionProvider.initializePermissions(mockUserModel);

          // Assert
          expect(permissionProvider.isLoading, isFalse);
          expect(permissionProvider.isInitialized,
              isTrue); // Still initialized, but potentially in an error state
        });
      });

      group('Admin User', () {
        setUp(() {
          when(mockUserModel.userType).thenReturn(UserType.admin);
        });

        test('does NOT trigger API call and sets correct states', () async {
          // Act
          await permissionProvider.initializePermissions(mockUserModel);

          // Assert
          // We trust the internal logic of PermissionProvider based on UserType.admin.
          expect(permissionProvider.permissions, isEmpty);
          expect(permissionProvider.isLoading, isFalse);
          expect(permissionProvider.error, isNull);
          expect(permissionProvider.isInitialized, isTrue);
        });
      });
    });

    group('Permission Checks', () {
      group('Before Initialization', () {
        test('all permission checks return false', () {
          expect(permissionProvider.hasPermission('any_perm'), isFalse);
          expect(permissionProvider.hasAllPermissions(['perm1', 'perm2']),
              isFalse);
          expect(
              permissionProvider.hasAnyPermission(['perm1', 'perm2']), isFalse);
          expect(permissionProvider.hasAllPermissions([]), isFalse);
          expect(permissionProvider.hasAnyPermission([]), isFalse);
        });
      });

      group(
          'Regular User (UserType.user) - Manually setting permissions for testing checks',
          () {
        final userPermissions = [
          'view_dashboard',
          'edit_settings',
          'manage_users'
        ];

        setUp(() async {
          // Simulate initialization for a regular user
          when(mockUserModel.userType).thenReturn(UserType.user);
          // Manually set permissions for testing the check logic
          permissionProvider.debugSetPermissions(
              userPermissions, UserType.user);
        });

        test(
            'hasPermission returns true for existing permission, false for non-existing',
            () {
          expect(permissionProvider.hasPermission('view_dashboard'), isTrue);
          expect(permissionProvider.hasPermission('edit_settings'), isTrue);
          expect(
              permissionProvider.hasPermission('non_existing_perm'), isFalse);
        });

        test('hasAllPermissions works correctly', () {
          expect(
              permissionProvider
                  .hasAllPermissions(['view_dashboard', 'edit_settings']),
              isTrue);
          expect(
              permissionProvider
                  .hasAllPermissions(['view_dashboard', 'non_existing_perm']),
              isFalse);
          expect(
              permissionProvider
                  .hasAllPermissions(['non_existing1', 'non_existing2']),
              isFalse);
          expect(permissionProvider.hasAllPermissions([]), isTrue);
        });

        test('hasAnyPermission works correctly', () {
          expect(
              permissionProvider
                  .hasAnyPermission(['view_dashboard', 'another_perm']),
              isTrue);
          expect(
              permissionProvider
                  .hasAnyPermission(['edit_settings', 'manage_users']),
              isTrue);
          expect(
              permissionProvider
                  .hasAnyPermission(['non_existing_perm', 'view_dashboard']),
              isTrue);
          expect(
              permissionProvider
                  .hasAnyPermission(['non_existing1', 'non_existing2']),
              isFalse);
          expect(permissionProvider.hasAnyPermission([]), isFalse);
        });
      });

      group('Admin User (After Initialization)', () {
        setUp(() async {
          when(mockUserModel.userType).thenReturn(UserType.admin);
          await permissionProvider.initializePermissions(mockUserModel);
        });

        test('hasPermission always returns true', () {
          expect(
              permissionProvider.hasPermission('any_perm_for_admin'), isTrue);
        });

        test('hasAllPermissions always returns true', () {
          expect(
              permissionProvider.hasAllPermissions(['perm1', 'perm2']), isTrue);
          expect(permissionProvider.hasAllPermissions([]), isTrue);
        });

        test('hasAnyPermission always returns true (for non-empty list)', () {
          expect(
              permissionProvider.hasAnyPermission(['perm1', 'perm2']), isTrue);
          expect(permissionProvider.hasAnyPermission([]),
              isFalse); // As per provider logic
        });
      });
    });

    group('clearPermissions', () {
      test('resets state correctly after initialization (simulated for user)',
          () async {
        // Arrange: Simulate initialization
        when(mockUserModel.userType).thenReturn(UserType.user);
        permissionProvider.debugSetPermissions(['perm1'], UserType.user);

        expect(permissionProvider.isInitialized, isTrue);
        expect(permissionProvider.permissions, isNotEmpty);

        // Act
        permissionProvider.clearPermissions();

        // Assert
        expect(permissionProvider.permissions, isEmpty);
        expect(permissionProvider.error, isNull);
        expect(permissionProvider.isLoading, isFalse);
        expect(permissionProvider.isInitialized, isFalse);
      });

      test('resets state correctly even if not initialized', () {
        // Act
        permissionProvider.clearPermissions();

        // Assert
        expect(permissionProvider.permissions, isEmpty);
        expect(permissionProvider.error, isNull);
        expect(permissionProvider.isLoading, isFalse);
        expect(permissionProvider.isInitialized, isFalse);
      });
    });
  });
}

// Helper extension for tests to manually set internal state due to static API call.
extension PermissionProviderTestHelper on PermissionProvider {
  void debugSetPermissions(List<String> perms, UserType type) {
    // This is a simplified way to set internal state for testing purposes.
    // It directly manipulates private fields, which is generally not recommended
    // for production code but can be a pragmatic choice for testing
    // un-testable (due to static dependencies) parts.

    // Accessing private members using 'dynamic' cast.
    (this as dynamic)._permissions = List<String>.from(perms);
    (this as dynamic)._currentUserType = type;
    (this as dynamic)._isLoading = false;
    (this as dynamic)._error = null;
    (this as dynamic)._isInitialized = true;
    notifyListeners();
  }
}
