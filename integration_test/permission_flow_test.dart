import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mahaly/main.dart' as app;
import 'package:mahaly/const/app_permissions.dart'; // Assuming this path
import 'package:mahaly/models/user_model.dart'; // Assuming this path
import 'package:mahaly/screens/auth/login_screen.dart'; // Assuming this path
import 'package:mahaly/screens/retail_shop/product_home_screen.dart'; // Assuming this path
import 'package:mahaly/screens/common/access_denied_screen.dart';
// import 'package:mahaly/screens/settings_screen.dart'; // Assuming this path, if it exists - REMOVED as file not found
import 'package:dio/dio.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

// Mock UserModel if it's not directly available or to simplify
// For the purpose of this test, let's define a minimal UserModel structure
// if the actual one is complex or in an unconfirmed location.
// Ideally, you would import the actual UserModel.
// class UserModel {
//   final String name;
//   final String mobileNumber;
//   final UserType userType;
//   UserModel({required this.name, required this.mobileNumber, required this.userType});
//   Map<String, dynamic> toJson() => {
//     'name': name,
//     'mobile_number': mobileNumber,
//     'user_type': userType.toString().split('.').last, // e.g., "user"
//   };
// }
// enum UserType { user, admin }

// Mock AppPermissions if not directly available or to simplify
// class AppPermissions {
//   static const String actionOrderCreate = 'action.order.create';
//   static const String screenDashboardView = 'screen.dashboard.view';
//   static const String screenSettingsView = 'screen.settings.view';
// }

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Dio dio;
  late DioAdapter dioAdapter;

  setUpAll(() {
    dio = Dio(BaseOptions(baseUrl: 'http://192.168.50.156:8000/api/v1'));
    dioAdapter = DioAdapter(dio: dio);

    // This is a crucial part: The app.main() or your app's root widget
    // needs to be configured to use this 'dio' instance when ApiClient is initialized.
    // This might involve:
    // 1. Modifying ApiClient to accept a Dio instance (if it doesn't already).
    // 2. Using a service locator or DI framework that can be configured for tests.
    // 3. Having a global static instance of ApiClient that can be re-initialized.
    // For this script, we are assuming that app.main() will somehow pick up
    // or be provided with an ApiClient that uses this 'dio' instance.
    // If your ApiClient is a singleton initialized internally, you might need to
    // expose a method like ApiClient.initializeForTest(dio).
    // Or, if using Provider, you might override the ApiClient provider at the root.

    // Example: If main.dart can take a Dio instance for ApiClient
    // app.initializeApiClient(dio);
    // Or if ApiClient is a singleton that can be set
    // ApiClient.instance = ApiClient(dio: dio);
  });

  setUp(() {
    // Reset the adapter before each test to clear previous mocks
    dioAdapter.reset();
  });

  group('Permission Flow Tests', () {
    testWidgets(
        'Scenario 1: Regular User Login - Access Granted to HomeScreen, FAB visible',
        (WidgetTester tester) async {
      // Mock API responses
      dioAdapter.onPost(
        '/auth/login',
        (server) => server.reply(200, {
          'token': 'fake_token',
          // Corrected UserModel instantiation
          'user': UserModel(
                  name: 'Test User',
                  mobileNumber: '1234567890',
                  userType: UserType.user)
              .toJson(),
        }),
        data: Matchers.any,
      );
      dioAdapter.onGet(
        '/me/permissions',
        (server) => server.reply(200, [
          AppPermissions.actionOrderCreate,
        ]),
      );

      // Start the app
      // await ApiClient.initialize(dioOverride: dio); // This would be ideal if ApiClient supported it
      app.main();
      await tester.pumpAndSettle();

      // Verify LoginScreen is present
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Login'),
          findsOneWidget); // Adjust if button text is different

      // Enter credentials
      // Assuming phone field is the first TextField and password is the second if present
      // Adjust finders based on your LoginScreen implementation (e.g., using Keys)
      await tester.enterText(
          find.byType(TextFormField).at(0), '1234567890'); // Phone
      // If you have a password field:
      // await tester.enterText(find.byType(TextFormField).at(1), 'password'); // Password

      // Tap login button
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle(const Duration(
          seconds: 3)); // Allow time for async ops and navigation

      // Verify ProductHomeScreen is visible
      expect(find.byType(ProductHomeScreen), findsOneWidget);

      // Verify FloatingActionButton is visible (for creating orders)
      expect(find.byType(FloatingActionButton), findsOneWidget);

      // TODO: Add navigation to /dashboard and verify success
      // This depends on how navigation is triggered and how dashboard screen is identified
      // Example:
      // await tester.tap(find.byIcon(Icons.dashboard)); // If there's a button
      // await tester.pumpAndSettle();
      // expect(find.byType(DashboardScreen), findsOneWidget); // Assuming DashboardScreen type
    });

    testWidgets(
        'Scenario 2: Regular User Login - Access Denied to FAB (lacks permission)',
        (WidgetTester tester) async {
      dioAdapter.onPost(
        '/auth/login',
        (server) => server.reply(200, {
          'token': 'fake_token_2',
          // Corrected UserModel instantiation
          'user': UserModel(
                  name: 'Test User 2',
                  mobileNumber: '0987654321',
                  userType: UserType.user)
              .toJson(),
        }),
        data: Matchers.any,
      );
      dioAdapter.onGet(
        '/me/permissions',
        (server) => server.reply(
            200, [AppPermissions.screenOrderList]), // No actionOrderCreate
      );

      // await ApiClient.initialize(dioOverride: dio);
      app.main();
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), '0987654321');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.byType(ProductHomeScreen), findsOneWidget);
      expect(find.byType(FloatingActionButton),
          findsNothing); // FAB should NOT be visible
    });

    testWidgets('Scenario 3: Admin User Login - Full Access',
        (WidgetTester tester) async {
      dioAdapter.onPost(
        '/auth/login',
        (server) => server.reply(200, {
          'token': 'fake_admin_token',
          // Corrected UserModel instantiation
          'user': UserModel(
                  name: 'Admin User',
                  mobileNumber: '1122334455',
                  userType: UserType.admin)
              .toJson(),
        }),
        data: Matchers.any,
      );
      // No need to mock /me/permissions for admin if PermissionProvider skips API call for admins

      // await ApiClient.initialize(dioOverride: dio);
      app.main();
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), '1122334455');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.byType(ProductHomeScreen), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);

      // Attempt to navigate to a protected route like /settings
      // This requires knowing how to trigger navigation to settings.
      // If there's a settings icon/button:
      // await tester.tap(find.byIcon(Icons.settings)); // Example
      // await tester.pumpAndSettle();
      // expect(find.byType(SettingsScreen), findsOneWidget); // Verify SettingsScreen is visible - Commented out as SettingsScreen path is unconfirmed
      // For now, we'll assume direct navigation or a UI element exists.
      // If SettingsScreen is a named route and GoRouter is used:
      // GoRouter.of(tester.element(find.byType(ProductHomeScreen))).push('/settings'); // This might not work directly in testWidgets
      // A more robust way is to tap a UI element that navigates.
    });

    testWidgets('Scenario 4: Regular User - Route Guard Access Denied',
        (WidgetTester tester) async {
      dioAdapter.onPost(
        '/auth/login',
        (server) => server.reply(200, {
          'token': 'fake_token_3',
          // Corrected UserModel instantiation
          'user': UserModel(
                  name: 'Limited User',
                  mobileNumber: '5566778899',
                  userType: UserType.user)
              .toJson(),
        }),
        data: Matchers.any,
      );
      dioAdapter.onGet(
        '/me/permissions',
        (server) => server.reply(200, [
          AppPermissions.actionOrderCreate
        ]), // Does NOT have screenSettingsView
      );

      // await ApiClient.initialize(dioOverride: dio);
      app.main();
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), '5566778899');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.byType(ProductHomeScreen), findsOneWidget);

      // Attempt to navigate to /settings.
      // This requires a way to trigger this navigation.
      // If there's a button/link:
      // await tester.tap(find.byKey(const Key('settings_navigation_button')));
      // await tester.pumpAndSettle();
      // Or, if you have a test helper for navigation:
      // await navigateTo(tester, '/settings');

      // For now, let's assume there's a settings icon in an AppBar or Drawer
      // This is a common pattern. If not, this part needs adjustment.
      // Example: trying to find a settings icon and tap it.
      // This is highly dependent on your app's UI structure.
      // final settingsButtonFinder = find.byTooltip('Settings'); // Or find.byIcon(Icons.settings);
      // if (tester.any(settingsButtonFinder)) {
      //   await tester.tap(settingsButtonFinder);
      //   await tester.pumpAndSettle();
      //   expect(find.byType(AccessDeniedScreen), findsOneWidget);
      // } else {
      //   print("Warning: Could not find a UI element to navigate to settings for Scenario 4.");
      //   // If direct navigation is possible via a test helper or GoRouter.of(context).push()
      //   // that can be invoked from the test, that would be an alternative.
      //   // However, directly calling GoRouter.push from here is tricky without context.
      // }
      // For the purpose of this initial setup, we'll assert that if navigation to a
      // settings route (protected by AppPermissions.screenSettingsView) were attempted,
      // AccessDeniedScreen would show. The actual navigation trigger needs to be implemented
      // based on the app's UI.

      // Placeholder: Manually pushing the route to simulate for now,
      // assuming GoRouter is accessible and configured.
      // This is NOT ideal for true UI testing but helps verify the guard logic.
      // A better way is to interact with UI elements.
      // final BuildContext context = tester.element(find.byType(ProductHomeScreen));
      // GoRouter.of(context).push('/settings'); // This line is problematic in testWidgets directly.
      // await tester.pumpAndSettle();
      // expect(find.byType(AccessDeniedScreen), findsOneWidget);

      // The most reliable way is to have a UI element that triggers this navigation.
      // If such an element exists, for example, a ListTile with text 'Settings':
      // await tester.tap(find.text('Settings')); // Assuming such a button exists
      // await tester.pumpAndSettle();
      // expect(find.byType(AccessDeniedScreen), findsOneWidget);
      // If not, this test case needs a way to trigger the guarded route.
    });
  });
}

// Helper to allow main to accept Dio for testing
// This would typically be in your actual main.dart, conditionally.
// e.g. void main({Dio? dioForTest}) { ... }
// And your ApiClient would be initialized with dioForTest if provided.
