import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/main.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/screens/auth/reset_password_screen.dart';
import 'package:mahaly/screens/cash/cash_screen.dart';
import 'package:mahaly/screens/checks/payable_checks_screen.dart';
import 'package:mahaly/screens/checks/receivable_checks_screen.dart';
import 'package:mahaly/screens/contact/add_payment_screen.dart';
import 'package:mahaly/screens/contact/customer_detail_screen.dart';
import 'package:mahaly/screens/contact/customer_form_screen.dart';
import 'package:mahaly/screens/contact/customer_payments_screen.dart';
import 'package:mahaly/screens/contact/customer_list_screen.dart';
import 'package:mahaly/screens/dashboard_screen.dart';
import 'package:mahaly/screens/expenses/expense_detail_screen.dart';
import 'package:mahaly/screens/expenses/expense_form.dart';
import 'package:mahaly/screens/expenses/expense_list_screen.dart';
import 'package:mahaly/screens/expenses/expense_payment_screen.dart';
import 'package:mahaly/screens/not_found_screen.dart'; // Add import for NotFoundScreen
import 'package:mahaly/screens/order_detail_screen.dart';
import 'package:mahaly/screens/orders/edit_order_screen.dart';
import 'package:mahaly/screens/products/product_attributes_form_screen.dart';
import 'package:mahaly/screens/products/product_form.dart';
import 'package:mahaly/screens/products/product_history_screen.dart';
import 'package:mahaly/screens/products/product_list_screen.dart';
import 'package:mahaly/screens/reports/income_statement_screen.dart';
import 'package:mahaly/screens/sale_screen.dart';
import 'package:mahaly/screens/sales/multi_payment_screen.dart';
import 'package:mahaly/screens/products/product_sales_report_screen.dart';
import 'package:mahaly/screens/sales/products_sales_report_screen.dart';
import 'package:mahaly/screens/sales/sales_report_screen.dart';
import 'package:mahaly/screens/splash_screen.dart';
import 'package:mahaly/screens/home_screen.dart';
import 'package:mahaly/screens/auth/login_screen.dart';
import 'package:mahaly/screens/vendor/purchase/purchase_form_screen.dart';
import 'package:mahaly/screens/vendor/purchase/purchase_info_screen.dart';
import 'package:mahaly/screens/vendor/vendor_form_screen.dart';
import 'package:mahaly/screens/vendor/vendor_info_screen.dart';
import 'package:mahaly/screens/vendor/vendor_list_screen.dart';
import 'package:mahaly/screens/vendor/vendor_payment_list_screen.dart';
import 'package:mahaly/screens/warehouse_screen.dart';
import 'package:mahaly/screens/reservations/reservation_list_screen.dart'; // Added
import 'package:mahaly/screens/reservations/reservation_detail_screen.dart'; // Added
import 'package:mahaly/screens/reservations/reservation_form_screen.dart'; // Added
import 'package:mahaly/screens/reservations/product_reservations_screen.dart'; // Added
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/screens/feature_disabled_screen.dart'; // Added
import 'package:mahaly/const/feature_names.dart';
import 'package:mahaly/screens/transformations/transformation_list_screen.dart';
import 'package:mahaly/screens/transformations/create_transformation_screen.dart';
import 'package:mahaly/screens/transformations/transformation_detail_screen.dart';
import 'package:mahaly/screens/purchase/purchase_screen.dart';

Future<Object?> navigateTo(String path,
    {bool forceGo = false, Object? extra}) async {
  if (kIsWeb || forceGo) {
    router.go(path, extra: extra);
    return null;
  } else {
    return await router.push(path, extra: extra);
  }
}

final GoRouter router = GoRouter(
  errorBuilder: (context, state) {
    mainContext = context;
    return NotFoundScreen(path: state.uri.toString());
  },
  redirect: (context, state) async {
    // Skip redirect for these paths to avoid loops
    // if (state.matchedLocation == '/' ||
    //     state.matchedLocation == '/login' ||
    //     state.matchedLocation == '/reset-password') {
    //   return null;
    // }
    // // Skip the check if not initialized yet (let splash screen handle it)
    // if (!UserManager.isInitialized) {
    //   return null;
    // }
    // await UserManager.initialize();
    // // Use synchronous getters instead of async calls
    // final user = UserManager.user;
    // if (user == null) {
    //   return '/login';
    // }
    //
    // final store = UserManager.store;
    // if (store == null) {
    //   return '/create-store';
    // }
    //
    // // Allow navigation to continue
    // return null;
  },
  routes: [
    _buildFeatureDisabledRoute(), // Add this at the start of routes
    GoRoute(
      path: '/',
      builder: (context, state) {
        mainContext = context;
        return const SplashScreen();
      },
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) {
        mainContext = context;
        return const HomeScreen();
      },
    ),
    // GoRoute(
    //   path: '/create-store',
    //   builder: (context, state) {
    //     mainContext = context;
    //     return const CreateStoreScreen();
    //   },
    // ),
    GoRoute(
      path: '/login',
      builder: (context, state) {
        mainContext = context;
        return const LoginScreen();
      },
    ),
    GoRoute(
      path: '/sales',
      builder: (context, state) {
        mainContext = context;
        return const SaleScreen();
      },
    ),
    GoRoute(
      path: '/multi-payment',
      builder: (context, state) {
        mainContext = context;
        return MultiPaymentScreen();
      },
    ),
    GoRoute(
      path: '/sales-report',
      builder: (context, state) {
        mainContext = context;
        return const SalesReportScreen();
      },
    ),
    GoRoute(
      name: 'order',
      path: '/order/:id',
      builder: (context, state) {
        mainContext = context;
        return OrderDetailScreen(orderId: state.pathParameters['id']);
      },
    ),
    GoRoute(
      path: '/edit-order',
      builder: (context, state) {
        mainContext = context;
        final order = state.extra! as OrderModel;
        return EditOrderScreen(order: order);
      },
    ),
    GoRoute(
      path: '/products-sales-report',
      builder: (context, state) {
        mainContext = context;
        return const ProductsSalesReportScreen();
      },
    ),
    GoRoute(
      path: '/products-list',
      redirect: (context, state) {
        final store = UserManager.store;
        if (store == null) return '/login';

        if (store.storeType != StoreType.carWash &&
            store.storeType != StoreType.restaurant) {
          return '/home';
        }
        return null;
      },
      builder: (context, state) {
        mainContext = context;
        return const ProductListScreen();
      },
    ),
    GoRoute(
      path: '/warehouse',
      redirect: _featureRedirect(
          (store) => store.enableWarehouse, '/home', FeatureNames.warehouse),
      builder: (context, state) {
        mainContext = context;
        return const WarehouseScreen();
      },
    ),
    GoRoute(
      path: '/customers',
      redirect: _featureRedirect(
          (store) => store.enableCustomers, '/home', FeatureNames.customers),
      builder: (context, state) {
        mainContext = context;
        return CustomerListScreen();
      },
    ),
    GoRoute(
      path: '/expenses',
      redirect: _featureRedirect(
          (store) => store.enableExpenses, '/home', FeatureNames.expenses),
      builder: (context, state) {
        mainContext = context;
        return const ExpenseListScreen();
      },
    ),
    GoRoute(
      path: '/expense/add',
      redirect: _featureRedirect(
          (store) => store.enableExpenses, '/home', FeatureNames.expenses),
      builder: (context, state) {
        mainContext = context;
        return const ExpenseFormScreen();
      },
    ),
    GoRoute(
      path: '/expense/edit',
      redirect: _featureRedirect(
          (store) => store.enableExpenses, '/home', FeatureNames.expenses),
      builder: (context, state) {
        mainContext = context;
        final expense = state.extra! as ExpenseModel;
        return ExpenseFormScreen(expense: expense);
      },
    ),
    GoRoute(
      path: '/contact/:contactId',
      redirect: _featureRedirect(
          (store) => store.enableCustomers, '/home', FeatureNames.customers),
      builder: (context, state) {
        mainContext = context;
        return CustomerDetailScreen(
          contactId: state.pathParameters['contactId'],
        );
      },
    ),
    GoRoute(
      path: '/contact-form',
      redirect: _featureRedirect(
          (store) => store.enableCustomers, '/home', FeatureNames.customers),
      builder: (context, state) {
        mainContext = context;
        if (state.extra != null) {
          final contact = state.extra! as ContactModel;
          return ContactFormScreen(contact: contact);
        }
        return ContactFormScreen();
      },
    ),
    GoRoute(
      path: '/add-contact-payment',
      redirect: _featureRedirect(
          (store) => store.enableCustomers, '/home', FeatureNames.customers),
      builder: (context, state) {
        mainContext = context;
        return AddPaymentScreen();
      },
    ),
    GoRoute(
      name: 'contact-payments',
      path: '/contact-payments/:contactId',
      redirect: _featureRedirect(
          (store) => store.enableCustomers, '/home', FeatureNames.customers),
      builder: (context, state) {
        mainContext = context;
        return ContactPaymentsScreen(
          contactId: int.parse(state.pathParameters['contactId']!),
        );
      },
    ),
    GoRoute(
      path: '/vendor-form',
      redirect: _featureRedirect(
          (store) => store.enableVendors, '/home', FeatureNames.vendors),
      builder: (context, state) {
        mainContext = context;
        if (state.extra != null) {
          final vendor = state.extra! as ContactModel;
          return VendorFormScreen(vendor: vendor);
        }
        return const VendorFormScreen();
      },
    ),
    GoRoute(
      path: '/vendors',
      redirect: _featureRedirect(
          (store) => store.enableVendors, '/home', FeatureNames.vendors),
      builder: (context, state) {
        mainContext = context;
        return const VendorListScreen();
      },
    ),
    GoRoute(
      name: 'vendor-info',
      path: '/vendors/:vendorId',
      redirect: _featureRedirect(
          (store) => store.enableVendors, '/home', FeatureNames.vendors),
      builder: (context, state) {
        mainContext = context;
        return VendorInfoScreen(vendorId: state.pathParameters['vendorId']);
      },
    ),
    GoRoute(
      name: 'purchase-form',
      path: '/purchase/:vendorId',
      redirect: _featureRedirect(
          (store) => store.enableVendors, '/home', FeatureNames.vendors),
      builder: (context, state) {
        mainContext = context;
        final purchase = state.extra! as PurchaseModel;
        return PurchaseFormScreen(
          vendorId: state.pathParameters['vendorId'],
          purchase: purchase,
        );
      },
    ),
    GoRoute(
      path: '/vendor/:vendorId/purchase/:purchaseId',
      redirect: _featureRedirect(
          (store) => store.enableVendors, '/home', FeatureNames.vendors),
      builder: (context, state) {
        mainContext = context;
        return PurchaseInfoScreen(
          vendorId: state.pathParameters['vendorId']!,
          purchaseId: state.pathParameters['purchaseId']!,
        );
      },
    ),
    GoRoute(
      path: '/receivable-checks',
      redirect: _featureRedirect(
          (store) => store.enableChecks, '/home', FeatureNames.checks),
      builder: (context, state) {
        mainContext = context;
        return const ReceivableChecksScreen();
      },
    ),
    GoRoute(
      path: '/payable-checks',
      redirect: _featureRedirect(
          (store) => store.enableChecks, '/home', FeatureNames.checks),
      builder: (context, state) {
        mainContext = context;
        return const PayableChecksScreen();
      },
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) {
        mainContext = context;
        return const DashboardScreen();
      },
    ),
    GoRoute(
      name: 'vendor-payments',
      path: '/vendor/:vendorId/payments',
      redirect: _featureRedirect(
          (store) => store.enableVendors, '/home', FeatureNames.vendors),
      builder: (context, state) {
        mainContext = context;
        return VendorPaymentListScreen(
            vendorId: state.pathParameters['vendorId']);
      },
    ),
    GoRoute(
      path: '/expense-detail/:id',
      redirect: _featureRedirect(
          (store) => store.enableExpenses, '/home', FeatureNames.expenses),
      builder: (context, state) {
        mainContext = context;
        return ExpenseDetailScreen(expenseId: state.pathParameters['id']);
      },
    ),
    GoRoute(
      path: '/expense-payment',
      redirect: _featureRedirect(
          (store) => store.enableExpenses, '/home', FeatureNames.expenses),
      builder: (context, state) {
        mainContext = context;
        final extra = state.extra! as Map<String, dynamic>;
        final expense = extra['expense'] as ExpenseModel;
        return ExpensePaymentScreen(expense: expense);
      },
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) {
        mainContext = context;
        return const ResetPasswordScreen();
      },
    ),
    GoRoute(
      path: '/product/:productId/sales-report',
      builder: (context, state) {
        mainContext = context;
        return ProductSalesReportScreen(
          productId: state.pathParameters['productId'],
          productName: state.extra.toString(),
        );
      },
    ),
    GoRoute(
      path: '/product/:productId/history',
      builder: (context, state) {
        mainContext = context;
        return ProductHistoryScreen(
          productId: state.pathParameters['productId'],
        );
      },
    ),
    GoRoute(
      path: '/cash',
      redirect: _featureRedirect((store) => store.enableCashTransactions,
          '/home', FeatureNames.cashTransactions),
      builder: (context, state) {
        mainContext = context;
        return const CashInfoScreen();
      },
    ),
    GoRoute(
      path: '/create-product-attributes',
      redirect: _featureRedirect((store) => store.enableProductAttributes,
          '/home', FeatureNames.productAttributes),
      builder: (context, state) {
        mainContext = context;
        return const AttributeCreationScreen();
      },
    ),
    GoRoute(
      path: '/product-form',
      builder: (context, state) {
        mainContext = context;
        if (state.extra != null) {
          final productId = state.extra! as dynamic;
          return ProductForm(productId: productId);
        }
        return const ProductForm(productId: null);
      },
    ),
    //IncomeStatementScreen
    GoRoute(
      path: '/income-statement',
      redirect: _featureRedirect((store) => store.enableCashTransactions,
          '/home', FeatureNames.incomeStatement),
      builder: (context, state) {
        mainContext = context;
        return const IncomeStatementScreen();
      },
    ),
    // Reservation Routes Start
    GoRoute(
      path: '/reservations',
      redirect: _featureRedirect((store) => store.enableReservation, '/home',
          FeatureNames.reservations),
      builder: (context, state) {
        mainContext = context;
        return const ReservationListScreen();
      },
      routes: [
        GoRoute(
          path: 'add', // Relative path: /reservations/add
          builder: (context, state) {
            mainContext = context;
            return const ReservationFormScreen(); // No ID for adding
          },
        ),
        GoRoute(
            path: ':id', // Relative path: /reservations/:id
            builder: (context, state) {
              mainContext = context;
              final reservationId = state.pathParameters['id'];
              return ReservationDetailScreen(reservationId: reservationId!);
            },
            routes: [
              GoRoute(
                path: 'edit', // Relative path: /reservations/:id/edit
                builder: (context, state) {
                  mainContext = context;
                  final reservationId = state.pathParameters['id'];
                  return ReservationFormScreen(
                      reservationId: reservationId); // Pass ID for editing
                },
              ),
            ]),
      ],
    ),
    // Product Reservations Route
    GoRoute(
      path: '/product-reservations',
      redirect: _featureRedirect((store) => store.enableReservation, '/home',
          FeatureNames.productReservations),
      builder: (context, state) {
        mainContext = context;
        final Map<String, dynamic>? extraData =
            state.extra as Map<String, dynamic>?;
        return ProductReservationsScreen(
          productId: extraData?['productId'],
          productName: extraData?['productName'],
        );
      },
    ),
    // Reservation Routes End

    // Transformation Routes Start
    GoRoute(
      path: '/transformations',
      redirect: _featureRedirect(
          // Added redirect
          (store) => store.enableProductTransformation,
          '/home',
          FeatureNames.productTransformation),
      // Added feature name constant (assuming it exists or will be added)
      builder: (context, state) {
        mainContext = context;
        return const TransformationListScreen();
      },
      routes: [
        GoRoute(
          path: 'add', // Relative path: /transformations/add
          builder: (context, state) {
            mainContext = context;
            return const CreateTransformationScreen();
          },
        ),
        GoRoute(
          path: ':id', // Relative path: /transformations/:id
          builder: (context, state) {
            mainContext = context;
            final transformationId =
                int.tryParse(state.pathParameters['id'] ?? '');
            if (transformationId == null) {
              // Handle invalid ID, maybe redirect to list or show error
              return const NotFoundScreen(
                  path: '/transformations'); // Or a specific error screen
            }
            return TransformationDetailScreen(
                transformationId: transformationId);
          },
        ),
      ],
    ),
    // Transformation Routes End

    // Purchase Screen Route
    GoRoute(
      path: '/purchase',
      // Optional: Add redirect if needed based on store features
      // redirect: _featureRedirect((store) => store.enablePurchases, '/home', FeatureNames.purchases), // Assuming enablePurchases exists
      builder: (context, state) {
        mainContext = context;
        return const PurchaseScreen();
      },
    ),
  ],
);

String? Function(BuildContext, GoRouterState) _featureRedirect(
    bool Function(StoreModel store) featureCheck, String redirectTo,
    [String? featureName]) {
  return (context, state) {
    final store = UserManager.store;
    if (store == null) return '/login';
    if (!featureCheck(store)) {
      // Add the feature disabled route if not already accessing it
      if (state.uri.path != '/feature-disabled') {
        return '/feature-disabled?feature=${featureName ?? 'requested'}';
      }
    }
    return null;
  };
}

// Update the feature disabled route to read from query parameters
GoRoute _buildFeatureDisabledRoute() {
  return GoRoute(
    path: '/feature-disabled',
    builder: (context, state) {
      mainContext = context;
      final featureName = state.uri.queryParameters['feature'] ?? 'requested';
      return FeatureDisabledScreen(featureName: featureName);
    },
  );
}
