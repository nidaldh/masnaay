import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/models/user_model.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/auth_provider.dart'; // Assuming auth_provider.dart is in lib
import 'package:mahaly/screens/retail_shop/product_list_home_screen.dart';
import 'package:mahaly/utils/user_manager.dart'; // For UserManager.store
import 'package:mahaly/models/store_model.dart'; // For StoreModel
import 'package:mahaly/const/store_type.dart'; // For StoreType

// Import generated mocks
import 'product_home_screen_permission_test.mocks.dart';

@GenerateMocks([PermissionProvider, AuthProvider])
void main() {
  late MockPermissionProvider mockPermissionProvider;
  late MockAuthProvider mockAuthProvider;

  setUp(() {
    mockPermissionProvider = MockPermissionProvider();
    mockAuthProvider = MockAuthProvider();

    // Default stubs for PermissionProvider
    when(mockPermissionProvider.isInitialized).thenReturn(true);
    when(mockPermissionProvider.hasPermission(any)).thenReturn(false);
    when(mockPermissionProvider.hasAllPermissions(any)).thenReturn(false);
    when(mockPermissionProvider.hasAnyPermission(any)).thenReturn(false);

    // Default stubs for AuthProvider
    when(mockAuthProvider.isLoggedIn).thenReturn(true);
    when(mockAuthProvider.currentUser).thenReturn(UserModel(
        name: 'Test User',
        mobileNumber: '1234567890',
        userType: UserType.user));
    // Stubbing storeName as it's used in ProductHomeScreen's BaseScreen title
    // when(mockAuthProvider.storeName).thenReturn('Test Store');

    // Mock UserManager.store by saving a store instance.
    // ProductHomeScreen accesses UserManager.store directly via its getter.
    // We use saveStore which updates the internal _cachedStore.
    final testStore = StoreModel(
      id: 1, // Corrected to int
      storeName: 'Test Store from UserManager',
      userId: 'user1',
      storeType: StoreType.retailShop, // Corrected enum member
      // Other fields will use default values from StoreModel constructor
      // or are not strictly necessary for the FAB visibility test if not directly read by ProductHomeScreen.
    );
    // UserManager.saveStore is async, but for setup, we can call it without await
    // if the immediate effect on _cachedStore is sufficient and no SharedPreferences interaction is critical.
    // For robustness in tests that might depend on SharedPreferences, consider:
    // SharedPreferences.setMockInitialValues({});
    // await UserManager.saveStore(testStore);
    UserManager.saveStore(
        testStore); // Updates _cachedStore synchronously for the getter
  });

  tearDown(() async {
    // Reset UserManager._cachedStore by saving null
    // Ensure SharedPreferences are mocked if saveStore interacts with them heavily and needs isolation.
    // await SharedPreferences.setMockInitialValues({}); // If needed for tearDown isolation
    await UserManager.saveStore(null);
  });

  Widget createTestableProductHomeScreen() {
    return MaterialApp(
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<PermissionProvider>.value(
            value: mockPermissionProvider,
          ),
          ChangeNotifierProvider<AuthProvider>.value(
            value: mockAuthProvider,
          ),
        ],
        child: const MobileProductListScreen(),
      ),
    );
  }

  group('ProductHomeScreen FAB Permission Tests', () {
    testWidgets(
        'Scenario 1: User has AppPermissions.actionOrderCreate - FAB is visible',
        (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoggedIn).thenReturn(true);
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      when(mockPermissionProvider
              .hasPermission(AppPermissions.actionOrderCreate))
          .thenReturn(true);

      await tester.pumpWidget(createTestableProductHomeScreen());
      await tester
          .pumpAndSettle(); // Ensure all animations and frames are processed

      // Assert
      // The FAB for creating an order is the second FAB in the list,
      // identified by its association with AppPermissions.actionOrderCreate
      // and potentially its icon or tooltip if more specific finders are needed.
      // For now, we check if any FAB is found, assuming it's the one controlled by ProtectedWidget.
      // A more robust way would be to find the ProtectedWidget itself or give the FAB a key.
      expect(find.widgetWithIcon(FloatingActionButton, Icons.shopping_cart),
          findsOneWidget);
    });

    testWidgets(
        'Scenario 2: User lacks AppPermissions.actionOrderCreate - FAB is hidden',
        (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoggedIn).thenReturn(true);
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      when(mockPermissionProvider
              .hasPermission(AppPermissions.actionOrderCreate))
          .thenReturn(false); // Permission denied

      await tester.pumpWidget(createTestableProductHomeScreen());
      await tester.pumpAndSettle();

      // Assert
      expect(find.widgetWithIcon(FloatingActionButton, Icons.shopping_cart),
          findsNothing);
    });

    testWidgets('Scenario 3: Admin User - FAB is visible',
        (WidgetTester tester) async {
      // Arrange
      when(mockAuthProvider.isLoggedIn).thenReturn(true);
      // For an admin user, PermissionProvider.hasPermission returns true.
      // We simulate this by ensuring the mock returns true for the specific permission.
      // This aligns with PermissionProvider's internal admin check.
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      when(mockPermissionProvider
              .hasPermission(AppPermissions.actionOrderCreate))
          .thenReturn(true); // Admin effectively has all permissions

      // If direct UserType checking was part of ProtectedWidget, we'd also mock:
      // when(mockAuthProvider.currentUser).thenReturn(UserModel(name: 'Admin User', mobileNumber: '123', userType: UserType.admin));
      // And then ensure mockPermissionProvider.hasPermission reflects admin state:
      // e.g., when(mockPermissionProvider.hasPermission(any)).thenReturn(true);

      await tester.pumpWidget(createTestableProductHomeScreen());
      await tester.pumpAndSettle();

      // Assert
      expect(find.widgetWithIcon(FloatingActionButton, Icons.shopping_cart),
          findsOneWidget);
      // Verify that the permission check still occurs
      verify(mockPermissionProvider
              .hasPermission(AppPermissions.actionOrderCreate))
          .called(1);
    });
  });
}
