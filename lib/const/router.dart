import 'package:go_router/go_router.dart';
import 'package:mahaly/main.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/vendor/vendor_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_screen.dart';
import 'package:mahaly/screens/auth/reset_password_screen.dart';
import 'package:mahaly/screens/cash/cash_screen.dart';
import 'package:mahaly/screens/checks/payable_checks_screen.dart';
import 'package:mahaly/screens/checks/receivable_checks_screen.dart';
import 'package:mahaly/screens/customer/add_payment_screen.dart';
import 'package:mahaly/screens/customer/customer_detail_screen.dart';
import 'package:mahaly/screens/customer/customer_form_screen.dart';
import 'package:mahaly/screens/customer/customer_payments_screen.dart';
import 'package:mahaly/screens/customer/customer_list_screen.dart';
import 'package:mahaly/screens/dashboard.dart';
import 'package:mahaly/screens/expenses/expense_detail_screen.dart';
import 'package:mahaly/screens/expenses/expense_form.dart';
import 'package:mahaly/screens/expenses/expense_list_screen.dart';
import 'package:mahaly/screens/expenses/expense_payment_screen.dart';
import 'package:mahaly/screens/order_detail_screen.dart';
import 'package:mahaly/screens/orders/edit_order_screen.dart';
import 'package:mahaly/screens/products/product_attributes_form_screen.dart';
import 'package:mahaly/screens/products/product_form.dart';
import 'package:mahaly/screens/products/product_history_screen.dart';
import 'package:mahaly/screens/products/product_list_screen.dart';
import 'package:mahaly/screens/sale_screen.dart';
import 'package:mahaly/screens/sales/multi_payment_screen.dart';
import 'package:mahaly/screens/sales/product_sales_report_screen.dart';
import 'package:mahaly/screens/sales/products_sales_report_screen.dart';
import 'package:mahaly/screens/sales/sales_report_screen.dart';
import 'package:mahaly/screens/splash_screen.dart';
import 'package:mahaly/screens/home_screen.dart';
import 'package:mahaly/screens/create_store_screen.dart';
import 'package:mahaly/screens/auth/login_screen.dart';
import 'package:mahaly/screens/vendor/purchase/purchase_form_screen.dart';
import 'package:mahaly/screens/vendor/purchase/purchase_info_screen.dart';
import 'package:mahaly/screens/vendor/vendor_form_screen.dart';
import 'package:mahaly/screens/vendor/vendor_info_screen.dart';
import 'package:mahaly/screens/vendor/vendor_list_screen.dart';
import 'package:mahaly/screens/vendor/vendor_payment_list_screen.dart';
import 'package:mahaly/screens/warehouse_screen.dart';

final GoRouter router = GoRouter(
  routes: [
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
    GoRoute(
      path: '/create-store',
      builder: (context, state) {
        mainContext = context;
        return const CreateStoreScreen();
      },
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) {
        mainContext = context;
        return const LoginScreen();
      },
    ),
    //SalesScreen
    GoRoute(
      path: '/sales',
      builder: (context, state) {
        mainContext = context;
        return const SaleScreen();
      },
    ),
    //MultiPaymentScreen
    GoRoute(
      path: '/multi-payment',
      builder: (context, state) {
        mainContext = context;
        return MultiPaymentScreen();
      },
    ),
    //SalesReportScreen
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
    //EditOrderScreen
    GoRoute(
        path: '/edit-order',
        builder: (context, state) {
          mainContext = context;
          final order = state.extra! as OrderModel;
          return EditOrderScreen(order: order);
        }),

    GoRoute(
      path: '/products-sales-report',
      builder: (context, state) {
        mainContext = context;
        return const ProductsSalesReportScreen();
      },
    ),
    GoRoute(
      path: '/products-list',
      builder: (context, state) {
        mainContext = context;
        return const ProductListScreen();
      },
    ),
    GoRoute(
      path: '/warehouse',
      builder: (context, state) {
        mainContext = context;
        return const WarehouseScreen();
      },
    ),
    GoRoute(
      path: '/customers',
      builder: (context, state) {
        mainContext = context;
        return CustomerListScreen();
      },
    ),
    GoRoute(
      path: '/expenses',
      builder: (context, state) {
        mainContext = context;
        return const ExpenseListScreen();
      },
    ),
    GoRoute(
      path: '/expense/add',
      builder: (context, state) {
        mainContext = context;
        return const ExpenseFormScreen();
      },
    ),
    GoRoute(
      path: '/expense/edit',
      builder: (context, state) {
        mainContext = context;
        final expense = state.extra! as ExpenseModel;
        return ExpenseFormScreen(expense: expense);
      },
    ),

    GoRoute(
      path: '/customer',
      builder: (context, state) {
        mainContext = context;
        return CustomerDetailScreen(customer: state.extra! as CustomerModel);
      },
    ),
    GoRoute(
      path: '/customer-form',
      builder: (context, state) {
        mainContext = context;
        if (state.extra != null) {
          final customer = state.extra! as CustomerModel;
          return CustomerFormScreen(customer: customer);
        }
        return CustomerFormScreen();
      },
    ),
    GoRoute(
      path: '/add-payment',
      builder: (context, state) {
        mainContext = context;
        final extra = state.extra! as Map<String, dynamic>;
        final customer = extra['customer'] as CustomerModel;
        final unpaidAmount = extra['unpaidAmount'] as num;
        return AddPaymentScreen(
          customer: customer,
        );
      },
    ),
    GoRoute(
      name: 'customer-payments',
      path: '/customer-payments/:customerId',
      builder: (context, state) {
        mainContext = context;
        return CustomerPaymentsScreen(
          customerId: int.parse(state.pathParameters['customerId']!),
        );
      },
    ),
    GoRoute(
      path: '/vendor-form',
      builder: (context, state) {
        mainContext = context;
        if (state.extra != null) {
          final vendor = state.extra! as VendorModel;
          return VendorFormScreen(vendor: vendor);
        }
        return const VendorFormScreen();
      },
    ),
    //VendorListScreen
    GoRoute(
      path: '/vendors',
      builder: (context, state) {
        mainContext = context;
        return const VendorListScreen();
      },
    ),
    GoRoute(
      name: 'vendor-info',
      path: '/vendors/:vendorId',
      builder: (context, state) {
        mainContext = context;
        return VendorInfoScreen(vendorId: state.pathParameters['vendorId']);
      },
    ),
    GoRoute(
      name: 'purchase-form',
      path: '/vendor/:vendorId/purchase',
      builder: (context, state) {
        mainContext = context;
        //purchase
        if (state.extra != null) {
          final purchase = state.extra! as PurchaseModel;
          return PurchaseFormScreen(
              vendorId: state.pathParameters['vendorId'], purchase: purchase);
        }
        return PurchaseFormScreen(vendorId: state.pathParameters['vendorId']);
      },
    ),
    //PurchaseInfoScreen
    GoRoute(
      path: '/vendor/:vendorId/purchase/:purchaseId',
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
      builder: (context, state) {
        mainContext = context;
        return const ReceivableChecksScreen();
      },
    ),
    GoRoute(
      path: '/payable-checks',
      builder: (context, state) {
        mainContext = context;
        return const PayableChecksScreen();
      },
    ),
    //DashboardScreen
    GoRoute(
      path: '/dashboard',
      builder: (context, state) {
        mainContext = context;
        return const DashboardScreen();
      },
    ),
    GoRoute(
        path: '/vendor-payment',
        builder: (context, state) {
          mainContext = context;
          final extra = state.extra! as Map<String, dynamic>;
          final vendor = extra['vendor'] as VendorModel;
          return VendorPaymentScreen(
            vendor: vendor,
          );
        }),
    GoRoute(
      name: 'vendor-payments',
      path: '/vendor/:vendorId/payments',
      builder: (context, state) {
        mainContext = context;
        return VendorPaymentListScreen(
            vendorId: state.pathParameters['vendorId']);
      },
    ),
    GoRoute(
      path: '/expense-detail/:id',
      builder: (context, state) {
        mainContext = context;
        return ExpenseDetailScreen(expenseId: state.pathParameters['id']);
      },
    ),
//ExpensePaymentScreen
    GoRoute(
        path: '/expense-payment',
        builder: (context, state) {
          mainContext = context;
          final extra = state.extra! as Map<String, dynamic>;
          final expense = extra['expense'] as ExpenseModel;
          return ExpensePaymentScreen(expense: expense);
        }),
    GoRoute(
      path: '/create-store',
      builder: (context, state) {
        mainContext = context;
        return const CreateStoreScreen();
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
            productId: state.pathParameters['productId']);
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
      builder: (context, state) {
        mainContext = context;
        return const CashInfoScreen();
      },
    ),
    GoRoute(
      path: '/create-product-attributes',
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
  ],
);
