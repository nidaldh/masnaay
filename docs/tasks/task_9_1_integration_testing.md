# Task 9.1: Integration Testing & Final Setup

## 📋 Objective
Set up integration testing for the return system and ensure all components work together properly.

## 🎯 Deliverables

### 1. Provider Registration
**File:** `lib/main.dart`

```dart
// Add to providers list
MultiProvider(
  providers: [
    // ...existing providers...
    ChangeNotifierProvider(create: (context) => ReturnProvider()),
  ],
  child: MyApp(),
)
```

### 2. Integration Test
**File:** `integration_test/return_flow_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stocktaking/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Return System Integration Tests', () {
    testWidgets('Customer return flow test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Test navigation to return screen
      await tester.tap(find.byKey(const Key('returns_nav_item')));
      await tester.pumpAndSettle();

      // Test return type selection
      await tester.tap(find.byKey(const Key('customer_return_type')));
      await tester.pumpAndSettle();

      // Test method selection
      await tester.tap(find.byKey(const Key('product_specific_method')));
      await tester.pumpAndSettle();

      // Verify UI elements are present
      expect(find.byKey(const Key('return_product_search')), findsOneWidget);
      expect(find.byKey(const Key('return_summary_card')), findsOneWidget);
    });

    testWidgets('Supplier return flow test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to return screen
      await tester.tap(find.byKey(const Key('returns_nav_item')));
      await tester.pumpAndSettle();

      // Test supplier return type
      await tester.tap(find.byKey(const Key('supplier_return_type')));
      await tester.pumpAndSettle();

      // Test note-only method
      await tester.tap(find.byKey(const Key('note_only_method')));
      await tester.pumpAndSettle();

      // Verify note input is visible
      expect(find.byKey(const Key('return_note_input')), findsOneWidget);
    });

    testWidgets('Return permissions test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Test that return navigation is visible (assuming user has permissions)
      expect(find.byKey(const Key('returns_nav_item')), findsOneWidget);
    });
  });
}
```

### 3. Unit Tests
**File:** `test/providers/return_provider_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking/providers/return_provider.dart';
import 'package:stocktaking/models/return/return_model.dart';

void main() {
  group('ReturnProvider Tests', () {
    late ReturnProvider returnProvider;

    setUp(() {
      returnProvider = ReturnProvider();
    });

    test('Should initialize with default values', () {
      expect(returnProvider.returnType, ReturnType.customer);
      expect(returnProvider.returnMethod, ReturnMethod.productSpecific);
      expect(returnProvider.selectedProducts, isEmpty);
      expect(returnProvider.totalAmount, 0.0);
    });

    test('Should update return type correctly', () {
      returnProvider.updateReturnType(ReturnType.supplier);
      expect(returnProvider.returnType, ReturnType.supplier);
    });

    test('Should update return method correctly', () {
      returnProvider.updateReturnMethod(ReturnMethod.noteOnly);
      expect(returnProvider.returnMethod, ReturnMethod.noteOnly);
    });

    test('Should add product correctly', () {
      final product = ReturnProductModel(
        id: '1',
        name: 'Test Product',
        barcode: '123456',
        returnQuantity: 2,
        unitPrice: 10.0,
      );

      returnProvider.addProduct(product);
      expect(returnProvider.selectedProducts.length, 1);
      expect(returnProvider.totalAmount, 20.0);
    });

    test('Should remove product correctly', () {
      final product = ReturnProductModel(
        id: '1',
        name: 'Test Product',
        barcode: '123456',
        returnQuantity: 2,
        unitPrice: 10.0,
      );

      returnProvider.addProduct(product);
      returnProvider.removeProduct('1');
      expect(returnProvider.selectedProducts, isEmpty);
      expect(returnProvider.totalAmount, 0.0);
    });

    test('Should clear all data correctly', () {
      final product = ReturnProductModel(
        id: '1',
        name: 'Test Product',
        barcode: '123456',
        returnQuantity: 2,
        unitPrice: 10.0,
      );

      returnProvider.addProduct(product);
      returnProvider.updateNote('Test note');
      returnProvider.clearReturn();

      expect(returnProvider.selectedProducts, isEmpty);
      expect(returnProvider.note, isEmpty);
      expect(returnProvider.totalAmount, 0.0);
    });
  });
}
```

### 4. Widget Tests
**File:** `test/widgets/return_widgets_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:stocktaking/providers/return_provider.dart';
import 'package:stocktaking/screens/return/widgets/return_type_selector.dart';
import 'package:stocktaking/screens/return/widgets/return_method_selector.dart';

void main() {
  group('Return Widget Tests', () {
    testWidgets('ReturnTypeSelector should display both options', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (context) => ReturnProvider(),
            child: const Scaffold(
              body: ReturnTypeSelector(),
            ),
          ),
        ),
      );

      expect(find.text('Customer Return'), findsOneWidget);
      expect(find.text('Supplier Return'), findsOneWidget);
    });

    testWidgets('ReturnMethodSelector should display both options', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (context) => ReturnProvider(),
            child: const Scaffold(
              body: ReturnMethodSelector(),
            ),
          ),
        ),
      );

      expect(find.text('Product Specific'), findsOneWidget);
      expect(find.text('Note Only'), findsOneWidget);
    });

    testWidgets('ReturnTypeSelector should update provider on tap', (WidgetTester tester) async {
      final returnProvider = ReturnProvider();

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: returnProvider,
            child: const Scaffold(
              body: ReturnTypeSelector(),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Supplier Return'));
      expect(returnProvider.returnType, ReturnType.supplier);
    });
  });
}
```

## ✅ Completion Criteria

- [ ] ReturnProvider registered in main.dart
- [ ] Integration tests pass successfully
- [ ] Unit tests for ReturnProvider pass
- [ ] Widget tests for return components pass
- [ ] All navigation flows work correctly
- [ ] Permissions are properly enforced
- [ ] API calls work with proper error handling
- [ ] Translations display correctly in both languages
- [ ] Return data persists correctly
- [ ] Contact integration shows return history

## 🔄 Integration Notes

1. **Provider Registration**: Ensure ReturnProvider is added to the MultiProvider in main.dart
2. **Test Data**: Use test data that matches your existing product/contact structure
3. **Permission Testing**: Test with different user permission levels
4. **API Testing**: Test with mock API responses and error scenarios
5. **Navigation Testing**: Verify deep linking and back navigation work correctly

## 📋 Final Checklist

- [ ] All task files implemented
- [ ] All tests passing
- [ ] Code reviewed and approved
- [ ] Documentation updated
- [ ] Ready for production deployment

## 🚀 Deployment Steps

1. Run all tests: `flutter test`
2. Run integration tests: `flutter test integration_test/`
3. Build and test on devices
4. Update version number
5. Deploy to production

---

**Next Steps:** This completes the return system implementation. Review all task files and begin implementation in the order specified in the main plan.
