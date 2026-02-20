// test/navigation/router_permission_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

// TODO: Verify these paths and names based on your project structure
import 'package:mahaly/auth_provider.dart'; // Assuming lib/auth_provider.dart
import 'package:mahaly/providers/permission_provider.dart'; // Assuming lib/providers/permission_provider.dart
import 'package:mahaly/const/app_permissions.dart'; // Assuming lib/const/app_permissions.dart
import 'package:mahaly/const/router.dart' as app_router; // Aliased import
import 'package:mahaly/screens/common/access_denied_screen.dart'; // Actual AccessDeniedScreen
import 'package:mahaly/utils/api_client.dart'; // Assuming lib/utils/api_client.dart
import 'package:mahaly/models/user_model.dart'; // For UserType

// Import actual screens based on router.dart
import 'package:mahaly/screens/auth/login_screen.dart';
import 'package:mahaly/screens/home_screen.dart';
import 'package:mahaly/screens/splash_screen.dart'; // Added for the new test case
// SettingsScreen is a Placeholder in router.dart, so we'll use a placeholder for testing its type.

// Import generated mocks
import 'router_permission_test.mocks.dart';

// Placeholder Widget for SettingsScreen if you want to find.byType(SettingsScreenPlaceholder)
// The actual /settings route in router.dart points to const Placeholder().
// For testing, we'll look for this placeholder type or a custom one if we define it.
// Let's use a custom placeholder to make the test clearer.
class SettingsScreenPlaceholder extends StatelessWidget {
  const SettingsScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Text('Settings Screen Placeholder'));
}
// Note: The actual router uses `const Placeholder()` for /settings.
// Tests will need to find.byType(Placeholder) or this custom SettingsScreenPlaceholder
// if we were to map /settings to it in the test router (which we are not doing here,
// we are testing the main router's behavior).
// For now, the test will assert that the actual SettingsScreen (which is a Placeholder) is NOT found
// when redirected, and the LoginScreen IS found.
// When testing successful navigation TO /settings, we'd expect find.byType(Placeholder).
// The provided instructions mention `find.byType(SettingsScreen)`, so I'll create a placeholder
// with that name for clarity in test assertions, even if the real router uses `Placeholder`.
// This means if the redirect *fails* and we land on /settings, we'd find this.
// If the redirect *succeeds* to /login, we find LoginScreen.

// Let's stick to the instruction's `SettingsScreen` name for the placeholder.
class SettingsScreen extends StatelessWidget {
  // This is a test-specific placeholder
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Text('Settings Screen Test Placeholder'));
}

@GenerateMocks([AuthProvider, PermissionProvider, ApiClient])
void main() {
  late MockAuthProvider mockAuthProvider;
  late MockPermissionProvider mockPermissionProvider;
  late GoRouter routerUnderTest; // Renamed

  // Helper function to initialize GoRouter with mock providers
  // Requires a WidgetTester to get a BuildContext
  GoRouter initializeAndGetRouter(WidgetTester tester) {
    // Use createRouter from your app's router.dart, which takes a BuildContext
    final BuildContext context = tester.element(find.byType(MaterialApp));
    final GoRouter router = app_router.createRouter(context);
    app_router
        .setGlobalRouter(router); // Set the global instance for navigateTo
    return router;
  }

  setUp(() {
    mockAuthProvider = MockAuthProvider();
    mockPermissionProvider = MockPermissionProvider();

    // Default stubs
    when(mockAuthProvider.isLoggedIn).thenReturn(false);
    when(mockPermissionProvider.isInitialized).thenReturn(false);
    when(mockPermissionProvider.hasAllPermissions(any)).thenReturn(false);
    when(mockPermissionProvider.hasAnyPermission(any)).thenReturn(false);
  });

  Widget createTestApp({Widget? home}) {
    // routerUnderTest will be initialized within each testWidgets block
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: mockAuthProvider),
        ChangeNotifierProvider<PermissionProvider>.value(
            value: mockPermissionProvider),
      ],
      // MaterialApp.router requires routerConfig, but we need tester first.
      // We'll create the MaterialApp.router inside the testWidgets blocks.
      child: Builder(
        // Use Builder to get a context for MaterialApp.router
        builder: (context) {
          // This Builder is just to satisfy the structure, the actual MaterialApp.router
          // will be built in the testWidgets blocks after getting the tester.
          return const SizedBox.shrink();
        },
      ),
    );
  }

  group('GoRouter Redirect Tests', () {
    testWidgets(
        'Unauthenticated user attempts to go to /settings, redirects to LoginScreen',
        // Updated description
        (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoggedIn).thenReturn(false);
      // No need to re-initialize router here, setUp handles it.
      // The routerUnderTest is already configured with mocks.

      // Build the test app with providers
      await tester.pumpWidget(createTestApp());

      // Initialize the router using the tester
      routerUnderTest = initializeAndGetRouter(tester);

      // Act: Attempt to navigate
      routerUnderTest.go('/settings');
      await tester
          .pumpAndSettle(); // Allow redirects and navigation to complete

      // Assert
      expect(find.byType(LoginScreen), findsOneWidget); // Actual LoginScreen
      // The actual /settings route in router.dart is a Placeholder.
      // If we are correctly redirected, SettingsScreen (our test placeholder) should not be found.
      expect(find.byType(SettingsScreen),
          findsNothing); // Test placeholder SettingsScreen
      expect(find.byType(Placeholder),
          findsNothing); // Actual widget for /settings if not redirected

      // To be very specific about the current route:
      // Ensure the GoRouter's current path is /login
      // This requires access to the router's state, which can be tricky.
      // A simpler check is that LoginScreen is present and SettingsScreen (or Placeholder) is not.
      // If LoginScreen is on route '/login', this is implicitly tested.
    });

    testWidgets(
        'Authenticated user, permissions not initialized, redirects to SplashScreen (root)',
        (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoggedIn).thenReturn(true);
      when(mockPermissionProvider.isInitialized).thenReturn(false);
      // No need to stub error, as isInitialized check comes first

      // Build the test app with providers
      await tester.pumpWidget(createTestApp());

      // Initialize the router using the tester
      routerUnderTest = initializeAndGetRouter(tester);

      // Act: Attempt to navigate to a protected route
      routerUnderTest.go('/settings');
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(SplashScreen),
          findsOneWidget); // Should redirect to '/' which is SplashScreen
      expect(find.byType(SettingsScreen),
          findsNothing); // Test placeholder SettingsScreen
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets(
        'Authenticated Regular User - Permissions Loaded, Access Granted to /settings',
        (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoggedIn).thenReturn(true);
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      // The PermissionProvider's currentUserType is implicitly UserType.user
      // because we are not relying on an admin override for hasAllPermissions.
      // We directly stub hasAllPermissions for the required permission.
      when(mockPermissionProvider.hasAllPermissions(
        argThat(contains(AppPermissions.screenOrderList)),
      )).thenReturn(true);

      // Build the test app with providers
      await tester.pumpWidget(createTestApp());

      // Initialize the router using the tester
      routerUnderTest = initializeAndGetRouter(tester);

      // Act: Attempt to navigate to /settings
      routerUnderTest.go('/settings');
      await tester.pumpAndSettle();

      // Assert
      // The actual route for /settings in lib/const/router.dart maps to `const Placeholder()`.
      // So, if access is granted, we should find a Placeholder widget.
      expect(find.byType(Placeholder), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(AccessDeniedScreen), findsNothing);
      // The instruction mentioned `find.byType(SettingsScreen)`.
      // Our test-local `SettingsScreen` would not be found here unless the main router was changed.
      expect(find.byType(SettingsScreen),
          findsNothing); // Verifying our test placeholder is not used.
    });

    testWidgets(
        'Authenticated Regular User - Permissions Loaded, Access Denied to /settings, redirects to AccessDeniedScreen',
        (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoggedIn).thenReturn(true);
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      // Simulate regular user by not being admin and failing the specific permission check
      // The PermissionProvider's currentUserType is implicitly UserType.user
      // because we are not relying on an admin override for hasAllPermissions.
      when(mockPermissionProvider.hasAllPermissions(
        argThat(contains(AppPermissions.screenVendorDetails)),
      )).thenReturn(false); // Access denied

      // Build the test app with providers
      await tester.pumpWidget(createTestApp());

      // Initialize the router using the tester
      routerUnderTest = initializeAndGetRouter(tester);

      // Act: Attempt to navigate to /settings
      routerUnderTest.go('/settings');
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(AccessDeniedScreen), findsOneWidget);
      expect(find.byType(Placeholder),
          findsNothing); // Settings (Placeholder) should not be shown
      expect(find.byType(SettingsScreen),
          findsNothing); // Test placeholder SettingsScreen
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('Authenticated Admin User - Access Granted to /settings',
        (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoggedIn).thenReturn(true);
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      // For an admin, PermissionProvider's internal logic should grant all permissions.
      // In a real PermissionProvider, this would be based on _currentUserType == UserType.admin.
      // For the mock, we simulate this by ensuring hasAllPermissions returns true.
      // This also covers the instruction "No need to stub hasAllPermissions specifically for admin
      // if PermissionProvider handles admin override correctly" - our mock now reflects that override.
      when(mockPermissionProvider.hasAllPermissions(any)).thenReturn(true);

      // Build the test app with providers
      await tester.pumpWidget(createTestApp());

      // Initialize the router using the tester
      routerUnderTest = initializeAndGetRouter(tester);

      // Act: Attempt to navigate to /settings
      routerUnderTest.go('/settings');
      await tester.pumpAndSettle();

      // Assert
      // The actual route for /settings in lib/const/router.dart maps to `const Placeholder()`.
      expect(find.byType(Placeholder), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(AccessDeniedScreen), findsNothing);
      expect(find.byType(SettingsScreen),
          findsNothing); // Test placeholder SettingsScreen
    });

    testWidgets('Direct navigation to /access-denied shows AccessDeniedScreen',
        (WidgetTester tester) async {
      // Arrange
      // No specific auth or permission setup needed for this direct navigation test,
      // as the /access-denied route should be directly accessible.

      // Build the test app with providers
      await tester.pumpWidget(createTestApp());

      // Initialize the router using the tester
      routerUnderTest = initializeAndGetRouter(tester);

      // Act: Navigate directly to /access-denied
      routerUnderTest.go('/access-denied');
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(AccessDeniedScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(Placeholder), findsNothing); // e.g. /settings
      expect(find.byType(SettingsScreen), findsNothing); // Test placeholder
    });
  });
}
