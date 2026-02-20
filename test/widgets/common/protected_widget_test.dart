import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import '../../../lib/const/app_permissions.dart';
import '../../../lib/models/user_model.dart';
import '../../../lib/providers/permission_provider.dart';
import '../../../lib/widgets/common/protected_widget.dart';

// Import the generated mock file
import 'protected_widget_test.mocks.dart';

// Annotate PermissionProvider for mock generation
@GenerateMocks([PermissionProvider])
void main() {
  late MockPermissionProvider mockPermissionProvider;

  setUp(() {
    mockPermissionProvider = MockPermissionProvider();
    // Default stubs
    when(mockPermissionProvider.isInitialized).thenReturn(true);
    when(mockPermissionProvider.hasPermission(any)).thenReturn(false);
    when(mockPermissionProvider.hasAllPermissions(any)).thenReturn(false);
    when(mockPermissionProvider.hasAnyPermission(any)).thenReturn(false);
    // It's important to provide a default for _currentUserType or ensure tests that rely on it stub it.
    // For now, we'll rely on hasPermission being stubbed directly for non-admin cases,
    // and specific admin tests will stub the user type or hasPermission accordingly.
    // If PermissionProvider had a direct getter for currentUserType that ProtectedWidget used,
    // we would stub that here. Based on current PermissionProvider, it's used internally.
  });

  Widget createTestWidget({
    required Widget child,
    Widget? replacement,
    String? permissionKey,
    List<String>? permissionKeys,
    PermissionCheckMode checkMode = PermissionCheckMode.hasPermission,
  }) {
    return MaterialApp(
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<PermissionProvider>.value(
            value: mockPermissionProvider,
          ),
        ],
        child: ProtectedWidget(
          permissionKey: permissionKey,
          permissionKeys: permissionKeys,
          checkMode: checkMode,
          replacement: replacement,
          child: child,
        ),
      ),
    );
  }

  group('ProtectedWidget Tests', () {
    testWidgets('Scenario 1: Permission Granted (Single Key) - shows child',
        (WidgetTester tester) async {
      // Arrange
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      when(mockPermissionProvider
              .hasPermission(AppPermissions.actionOrderCreate))
          .thenReturn(true);

      await tester.pumpWidget(createTestWidget(
        permissionKey: AppPermissions.actionOrderCreate,
        child: const Text('Visible'),
      ));

      // Assert
      expect(find.text('Visible'), findsOneWidget);
    });

    testWidgets(
        'Scenario 2: Permission Denied (Single Key) - shows replacement',
        (WidgetTester tester) async {
      // Arrange
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      when(mockPermissionProvider
              .hasPermission(AppPermissions.actionOrderCreate))
          .thenReturn(false);

      await tester.pumpWidget(createTestWidget(
        permissionKey: AppPermissions.actionOrderCreate,
        child: const Text('Hidden'),
        replacement: const Text('Replaced'),
      ));

      // Assert
      expect(find.text('Hidden'), findsNothing);
      expect(find.text('Replaced'), findsOneWidget);
    });

    testWidgets(
        'Scenario 2: Permission Denied (Single Key) - shows SizedBox.shrink when replacement is null',
        (WidgetTester tester) async {
      // Arrange
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      when(mockPermissionProvider
              .hasPermission(AppPermissions.actionOrderCreate))
          .thenReturn(false);

      await tester.pumpWidget(createTestWidget(
        permissionKey: AppPermissions.actionOrderCreate,
        child: const Text('Hidden'),
        // replacement is null by default in createTestWidget if not provided
      ));

      // Assert
      expect(find.text('Hidden'), findsNothing);
      expect(find.byType(SizedBox), findsOneWidget);
      final SizedBox sizedBox = tester.widget(find.byType(SizedBox));
      expect(sizedBox.width, 0); // SizedBox.shrink has 0 width and height
      expect(sizedBox.height, 0);
    });

    testWidgets(
        'Scenario 3: Admin User - shows child regardless of permissionKey',
        (WidgetTester tester) async {
      // Arrange
      when(mockPermissionProvider.isInitialized).thenReturn(true);
      // For an admin user, hasPermission should return true for any key.
      // This simulates the internal admin check within the actual PermissionProvider.
      when(mockPermissionProvider.hasPermission(any)).thenReturn(true);

      await tester.pumpWidget(createTestWidget(
        permissionKey: AppPermissions.actionOrderCreate, // Any permission key
        child: const Text('AdminVisible'),
      ));

      // Assert
      expect(find.text('AdminVisible'), findsOneWidget);
      // Verify that hasPermission was called with the specific key,
      // even though our stub for admin returns true for 'any'.
      verify(mockPermissionProvider
              .hasPermission(AppPermissions.actionOrderCreate))
          .called(1);
    });

    testWidgets('Scenario 4: Permissions Not Initialized - shows replacement',
        (WidgetTester tester) async {
      // Arrange
      when(mockPermissionProvider.isInitialized).thenReturn(false);
      // hasPermission should not be called if not initialized, so default stub is fine.

      await tester.pumpWidget(createTestWidget(
        permissionKey: AppPermissions.actionOrderCreate,
        child: const Text('Hidden'),
        replacement: const Text('NotInit'),
      ));

      // Assert
      expect(find.text('Hidden'), findsNothing);
      expect(find.text('NotInit'), findsOneWidget);
      verifyNever(mockPermissionProvider.hasPermission(any));
    });

    testWidgets(
        'Scenario 4: Permissions Not Initialized - shows SizedBox.shrink when replacement is null',
        (WidgetTester tester) async {
      // Arrange
      when(mockPermissionProvider.isInitialized).thenReturn(false);

      await tester.pumpWidget(createTestWidget(
        permissionKey: AppPermissions.actionOrderCreate,
        child: const Text('Hidden'),
        // replacement is null
      ));

      // Assert
      expect(find.text('Hidden'), findsNothing);
      expect(find.byType(SizedBox), findsOneWidget);
      final SizedBox sizedBox = tester.widget(find.byType(SizedBox));
      expect(sizedBox.width, 0);
      expect(sizedBox.height, 0);
      verifyNever(mockPermissionProvider.hasPermission(any));
    });

    group('Scenario 5: hasAllOf and hasAnyOf modes', () {
      const List<String> testKeys = [
        AppPermissions.actionProductCreate,
        AppPermissions.actionProductEdit,
      ];
      const List<String> singleTestKey = [AppPermissions.actionProductDelete];

      // --- hasAllOf ---
      testWidgets('hasAllOf - All Permissions Granted - shows child',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(true);
        when(mockPermissionProvider.hasAllPermissions(testKeys))
            .thenReturn(true);

        await tester.pumpWidget(createTestWidget(
          permissionKeys: testKeys,
          checkMode: PermissionCheckMode.hasAllOf,
          child: const Text('VisibleAll'),
        ));
        expect(find.text('VisibleAll'), findsOneWidget);
        verify(mockPermissionProvider.hasAllPermissions(testKeys)).called(1);
      });

      testWidgets('hasAllOf - Not All Permissions Granted - shows replacement',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(true);
        when(mockPermissionProvider.hasAllPermissions(testKeys))
            .thenReturn(false);

        await tester.pumpWidget(createTestWidget(
          permissionKeys: testKeys,
          checkMode: PermissionCheckMode.hasAllOf,
          child: const Text('HiddenAll'),
          replacement: const Text('ReplacedAll'),
        ));
        expect(find.text('HiddenAll'), findsNothing);
        expect(find.text('ReplacedAll'), findsOneWidget);
        verify(mockPermissionProvider.hasAllPermissions(testKeys)).called(1);
      });

      testWidgets('hasAllOf - Admin User - shows child',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(true);
        when(mockPermissionProvider.hasAllPermissions(any))
            .thenReturn(true); // Admin override

        await tester.pumpWidget(createTestWidget(
          permissionKeys: testKeys,
          checkMode: PermissionCheckMode.hasAllOf,
          child: const Text('AdminVisibleAll'),
        ));
        expect(find.text('AdminVisibleAll'), findsOneWidget);
        verify(mockPermissionProvider.hasAllPermissions(testKeys)).called(1);
      });

      testWidgets('hasAllOf - Permissions Not Initialized - shows replacement',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(false);

        await tester.pumpWidget(createTestWidget(
          permissionKeys: testKeys,
          checkMode: PermissionCheckMode.hasAllOf,
          child: const Text('HiddenAll'),
          replacement: const Text('NotInitAll'),
        ));
        expect(find.text('HiddenAll'), findsNothing);
        expect(find.text('NotInitAll'), findsOneWidget);
        verifyNever(mockPermissionProvider.hasAllPermissions(any));
      });

      // --- hasAnyOf ---
      testWidgets('hasAnyOf - At Least One Permission Granted - shows child',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(true);
        when(mockPermissionProvider.hasAnyPermission(testKeys))
            .thenReturn(true);

        await tester.pumpWidget(createTestWidget(
          permissionKeys: testKeys,
          checkMode: PermissionCheckMode.hasAnyOf,
          child: const Text('VisibleAny'),
        ));
        expect(find.text('VisibleAny'), findsOneWidget);
        verify(mockPermissionProvider.hasAnyPermission(testKeys)).called(1);
      });

      testWidgets('hasAnyOf - No Permissions Granted - shows replacement',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(true);
        when(mockPermissionProvider.hasAnyPermission(testKeys))
            .thenReturn(false);

        await tester.pumpWidget(createTestWidget(
          permissionKeys: testKeys,
          checkMode: PermissionCheckMode.hasAnyOf,
          child: const Text('HiddenAny'),
          replacement: const Text('ReplacedAny'),
        ));
        expect(find.text('HiddenAny'), findsNothing);
        expect(find.text('ReplacedAny'), findsOneWidget);
        verify(mockPermissionProvider.hasAnyPermission(testKeys)).called(1);
      });

      testWidgets('hasAnyOf - Admin User - shows child',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(true);
        when(mockPermissionProvider.hasAnyPermission(any))
            .thenReturn(true); // Admin override

        await tester.pumpWidget(createTestWidget(
          permissionKeys: testKeys,
          checkMode: PermissionCheckMode.hasAnyOf,
          child: const Text('AdminVisibleAny'),
        ));
        expect(find.text('AdminVisibleAny'), findsOneWidget);
        verify(mockPermissionProvider.hasAnyPermission(testKeys)).called(1);
      });

      testWidgets('hasAnyOf - Permissions Not Initialized - shows replacement',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(false);

        await tester.pumpWidget(createTestWidget(
          permissionKeys: testKeys,
          checkMode: PermissionCheckMode.hasAnyOf,
          child: const Text('HiddenAny'),
          replacement: const Text('NotInitAny'),
        ));
        expect(find.text('HiddenAny'), findsNothing);
        expect(find.text('NotInitAny'), findsOneWidget);
        verifyNever(mockPermissionProvider.hasAnyPermission(any));
      });

      // Test with a single key in the list for hasAllOf and hasAnyOf
      testWidgets('hasAllOf - Single Key Granted - shows child',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(true);
        when(mockPermissionProvider.hasAllPermissions(singleTestKey))
            .thenReturn(true);
        await tester.pumpWidget(createTestWidget(
          permissionKeys: singleTestKey,
          checkMode: PermissionCheckMode.hasAllOf,
          child: const Text('VisibleSingleAll'),
        ));
        expect(find.text('VisibleSingleAll'), findsOneWidget);
      });

      testWidgets('hasAnyOf - Single Key Granted - shows child',
          (WidgetTester tester) async {
        when(mockPermissionProvider.isInitialized).thenReturn(true);
        when(mockPermissionProvider.hasAnyPermission(singleTestKey))
            .thenReturn(true);
        await tester.pumpWidget(createTestWidget(
          permissionKeys: singleTestKey,
          checkMode: PermissionCheckMode.hasAnyOf,
          child: const Text('VisibleSingleAny'),
        ));
        expect(find.text('VisibleSingleAny'), findsOneWidget);
      });
    });
    // Test cases will be added here
  });
}
