import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/screens/auth/reset_password_screen.dart';
import 'package:mahaly/screens/cash/cash_screen.dart';
import 'package:mahaly/screens/checks/payable_checks_screen.dart';
import 'package:mahaly/screens/checks/receivable_checks_screen.dart';
import 'package:mahaly/screens/contact/list/unified_contact_list_screen.dart';
import 'package:mahaly/screens/payment/add_payment_screen.dart';
import 'package:mahaly/screens/payment_methods/payment_methods_list_screen.dart';
import 'package:mahaly/screens/payment_methods/payment_method_form_screen.dart';
import 'package:mahaly/screens/contact/detail/contact_detail_screen.dart';
import 'package:mahaly/screens/contact/form/contact_form_screen.dart';
import 'package:mahaly/screens/dashboard_screen.dart';
import 'package:mahaly/screens/expenses/expense_detail_screen.dart';
import 'package:mahaly/screens/expenses/expense_form.dart';
import 'package:mahaly/screens/expenses/expense_list_screen.dart';
import 'package:mahaly/screens/expenses/expense_payment_screen.dart';
import 'package:mahaly/screens/reports/purchase/purchase_report_screen.dart';
import 'package:mahaly/screens/reports/sales_report/sales_report_screen.dart';
import 'package:mahaly/screens/route/not_found_screen.dart';
import 'package:mahaly/screens/common/access_denied_screen.dart';
import 'package:mahaly/screens/order/order_detail/order_detail_screen.dart';
import 'package:mahaly/screens/products/product_attributes_form_screen.dart';
import 'package:mahaly/screens/products/form/product_form_screen.dart';
import 'package:mahaly/screens/products/product_history_screen.dart';
import 'package:mahaly/screens/reports/income_statment/income_statement_screen.dart';
import 'package:mahaly/screens/return/return_list_screen.dart';
import 'package:mahaly/screens/return/return_screen.dart';
import 'package:mahaly/screens/return/return_details_screen.dart';
import 'package:mahaly/screens/sale/sale_screen.dart';
import 'package:mahaly/screens/products/product_sales_report_screen.dart';
import 'package:mahaly/screens/products/product_details_screen.dart';
import 'package:mahaly/screens/reports/products_sales_report/products_sales_report_screen.dart';
import 'package:mahaly/screens/splash_screen.dart';
import 'package:mahaly/screens/route/home_screen.dart';
import 'package:mahaly/screens/auth/login_screen.dart';
import 'package:mahaly/screens/purchase/purchase_info/purchase_info_screen.dart';
import 'package:mahaly/screens/warehouse_screen.dart';
import 'package:mahaly/screens/reservations/reservation_list_screen.dart';
import 'package:mahaly/screens/reservations/reservation_detail_screen.dart';
import 'package:mahaly/screens/reservations/reservation_form_screen.dart';
import 'package:mahaly/screens/reservations/product_reservations_screen.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/screens/route/feature_disabled_screen.dart';
import 'package:mahaly/const/feature_names.dart';
import 'package:mahaly/screens/transformations/transformation_list_screen.dart';
import 'package:mahaly/screens/transformations/create_transformation_screen.dart';
import 'package:mahaly/screens/transformations/transformation_detail_screen.dart';
import 'package:mahaly/screens/purchase/purchase_screen.dart';
import 'package:mahaly/utils/router_utils.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/models/user_list_item_model.dart';
import 'package:mahaly/screens/admin/user_permissions/user_list_for_permissions_screen.dart';
import 'package:mahaly/screens/admin/user_permissions/edit_user_permissions_screen.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/providers/app_config_provider.dart';
import 'package:mahaly/screens/common/update_screen.dart';
import 'package:mahaly/screens/settings/app_settings_screen.dart';
import 'package:mahaly/screens/visit/list/visit_list_screen.dart';
import 'package:mahaly/screens/visit/add_visit/add_visit_screen.dart';
import 'package:mahaly/screens/store/store_status_screen.dart';
import 'package:mahaly/services/navigation_service.dart';

@Deprecated('Use NavigationService.instance.setRouter instead')
void setGlobalRouter(GoRouter router) {
  NavigationService.instance.setRouter(router);
}

@Deprecated('Use NavigationService.instance.push/go or context.push/go')
Future<Object?> navigateTo(String path,
    {bool forceGo = false, Object? extra}) async {
  if (forceGo) {
    NavigationService.instance.go(path, extra: extra);
    return null;
  } else {
    return await NavigationService.instance.push(path, extra: extra);
  }
}

List<RouteBase> get appRoutes => [
      GoRoute(
        name: 'settings',
        path: AppPaths.settings,
        builder: (context, state) => const AppSettingsScreen(),
      ),
      GoRoute(
        name: 'update',
        path: AppPaths.update,
        builder: (context, state) => const UpdateScreen(),
      ),
      _buildFeatureDisabledRoute(),
      GoRoute(
        name: 'splash',
        path: AppPaths.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: 'home',
        path: AppPaths.home,
        builder: (context, state) => const HomeScreen(),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state),
      ),
      GoRoute(
        name: 'storeStatus',
        path: AppPaths.storeStatus,
        builder: (context, state) => const StoreStatusScreen(),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state),
      ),
      GoRoute(
        name: 'login',
        path: AppPaths.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        name: 'sales',
        path: AppPaths.sales,
        builder: (context, state) => const SaleScreen(),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [AppPermissions.actionOrderCreate]),
      ),
      GoRoute(
        name: 'salesReport',
        path: AppPaths.salesReport,
        builder: (context, state) => const SalesReportScreen(),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [AppPermissions.screenOrderList]),
      ),
      GoRoute(
        name: 'order',
        path: AppPaths.order,
        builder: (context, state) =>
            OrderDetailScreen(orderId: state.pathParameters['id']),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [AppPermissions.screenOrderDetails]),
      ),
      GoRoute(
        name: 'editOrder',
        path: AppPaths.editOrder,
        builder: (context, state) {
          final order = state.extra! as OrderModel;
          return SaleScreen(order: order);
        },
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [AppPermissions.actionOrderEdit]),
      ),
      GoRoute(
        name: 'productsSalesReport',
        path: AppPaths.productsSalesReport,
        builder: (context, state) => const ProductsSalesReportScreen(),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [AppPermissions.screenOrderList]),
      ),
      GoRoute(
        name: 'warehouse',
        path: AppPaths.warehouse,
        redirect: _featureRedirect(
            (store) => store.enableWarehouse,
            AppPaths.home,
            FeatureNames.warehouse,
            [AppPermissions.screenProductList]),
        builder: (context, state) => const WarehouseScreen(),
      ),
      GoRoute(
        name: 'customers',
        path: AppPaths.customers,
        redirect: _featureRedirect(
            (store) => store.enableCustomers,
            AppPaths.home,
            FeatureNames.customers,
            [AppPermissions.screenCustomerList]),
        builder: (context, state) => UnifiedContactListScreen(
          initialContactType: ContactType.customer,
        ),
      ),
      GoRoute(
        name: 'visits',
        path: AppPaths.visits,
        redirect: _featureRedirect((store) => store.enableContactVisit,
            AppPaths.home, FeatureNames.visits, []),
        builder: (context, state) => const VisitListScreen(),
      ),
      GoRoute(
        name: 'addVisit',
        path: AppPaths.addVisit,
        redirect: _featureRedirect((store) => store.enableContactVisit,
            AppPaths.home, FeatureNames.visits, []),
        builder: (context, state) => const AddVisitScreen(),
      ),
      GoRoute(
        name: 'expenses',
        path: AppPaths.expenses,
        redirect: _featureRedirect(
            (store) => store.enableExpenses,
            AppPaths.home,
            FeatureNames.expenses,
            [AppPermissions.screenExpenseList]),
        builder: (context, state) => const ExpenseListScreen(),
      ),
      GoRoute(
        name: 'expenseAdd',
        path: AppPaths.expenseAdd,
        redirect: _featureRedirect(
            (store) => store.enableExpenses,
            AppPaths.home,
            FeatureNames.expenses,
            [AppPermissions.actionExpenseCreate]),
        builder: (context, state) => const ExpenseFormScreen(),
      ),
      GoRoute(
        name: 'expenseEdit',
        path: AppPaths.expenseEdit,
        redirect: _featureRedirect(
            (store) => store.enableExpenses,
            AppPaths.home,
            FeatureNames.expenses,
            [AppPermissions.actionExpenseEdit]),
        builder: (context, state) {
          final expense = state.extra! as ExpenseModel;
          return ExpenseFormScreen(expense: expense);
        },
      ),
      GoRoute(
        name: 'contact',
        path: AppPaths.contact,
        redirect: _featureRedirect(
            (store) => store.enableCustomers,
            AppPaths.home,
            FeatureNames.customers,
            [AppPermissions.screenCustomerDetails]),
        builder: (context, state) => ContactDetailScreen(
          contactId: state.pathParameters['contactId'],
        ),
      ),
      GoRoute(
        name: 'contactForm',
        path: AppPaths.contactForm,
        redirect: _featureRedirect((store) => store.enableCustomers,
            AppPaths.home, FeatureNames.customers, [
          AppPermissions.actionCustomerCreate,
          AppPermissions.actionCustomerEdit
        ]),
        builder: (context, state) {
          if (state.extra != null) {
            final contact = state.extra! as ContactModel;
            return ContactFormScreen(contact: contact);
          }
          return ContactFormScreen();
        },
      ),
      GoRoute(
        name: 'addPayment',
        path: AppPaths.addPayment,
        redirect: _featureRedirect((store) => store.enableCustomers,
            AppPaths.home, FeatureNames.customers, [
          AppPermissions.actionPaymentReceiveCreate,
          AppPermissions.actionPaymentPayCreate
        ]),
        builder: (context, state) => AddPaymentScreen(),
      ),
      GoRoute(
        name: 'paymentMethods',
        path: AppPaths.paymentMethods,
        redirect: _featureRedirect(
          (store) => true, // Available to all stores
          AppPaths.home,
          null,
          [], // No specific permissions required for now
        ),
        builder: (context, state) => const PaymentMethodsListScreen(),
      ),
      GoRoute(
        name: 'paymentMethodForm',
        path: AppPaths.paymentMethodForm,
        builder: (context, state) {
          final id = state.uri.queryParameters['id'];
          return PaymentMethodFormScreen(
            paymentMethodId: id != null ? int.tryParse(id) : null,
          );
        },
      ),
      GoRoute(
        name: 'vendorForm',
        path: AppPaths.vendorForm,
        redirect: _featureRedirect((store) => store.enableVendors,
            AppPaths.home, FeatureNames.vendors, [
          AppPermissions.actionVendorCreate,
          AppPermissions.actionVendorEdit
        ]),
        builder: (context, state) {
          if (state.extra != null) {
            final vendor = state.extra! as ContactModel;
            return ContactFormScreen(contact: vendor);
          }
          return const ContactFormScreen();
        },
      ),
      GoRoute(
        name: 'vendors',
        path: AppPaths.vendors,
        redirect: _featureRedirect(
            (store) => store.enableVendors,
            AppPaths.home,
            FeatureNames.vendors,
            [AppPermissions.screenVendorList]),
        builder: (context, state) => const UnifiedContactListScreen(
          initialContactType: ContactType.vendor,
        ),
      ),
      GoRoute(
        name: 'vendor-info',
        path: AppPaths.vendorInfo,
        redirect: _featureRedirect(
            (store) => store.enableVendors,
            AppPaths.home,
            FeatureNames.vendors,
            [AppPermissions.screenVendorDetails]),
        builder: (context, state) => ContactDetailScreen(
          contactId: state.pathParameters['vendorId'],
        ),
      ),
      GoRoute(
        name: 'purchase-form',
        path: AppPaths.purchaseForm,
        redirect: _featureRedirect(
            (store) => store.enableVendors,
            AppPaths.home,
            FeatureNames.vendors,
            [AppPermissions.actionPurchaseCreate]),
        builder: (context, state) {
          if (state.extra != null) {
            final purchase = state.extra! as PurchaseModel;
            return PurchaseScreen(purchase: purchase);
          }
          return PurchaseScreen();
        },
      ),
      GoRoute(
        name: 'vendorPurchase',
        path: AppPaths.vendorPurchase,
        redirect: _featureRedirect(
            (store) => store.enableVendors,
            AppPaths.home,
            FeatureNames.vendors,
            [AppPermissions.screenPurchaseDetails]),
        builder: (context, state) => PurchaseInfoScreen(
          vendorId: state.pathParameters['vendorId']!,
          purchaseId: state.pathParameters['purchaseId']!,
        ),
      ),
      GoRoute(
        name: 'receivableChecks',
        path: AppPaths.receivableChecks,
        redirect: _featureRedirect((store) => store.enableChecks, AppPaths.home,
            FeatureNames.checks, [AppPermissions.screenCheckReceivableList]),
        builder: (context, state) => const ReceivableChecksScreen(),
      ),
      GoRoute(
        name: 'payableChecks',
        path: AppPaths.payableChecks,
        redirect: _featureRedirect((store) => store.enableChecks, AppPaths.home,
            FeatureNames.checks, [AppPermissions.screenCheckPayableList]),
        builder: (context, state) => const PayableChecksScreen(),
      ),
      GoRoute(
        name: 'dashboard',
        path: AppPaths.dashboard,
        builder: (context, state) => const DashboardScreen(),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state),
      ),
      GoRoute(
        name: 'expenseDetail',
        path: AppPaths.expenseDetail,
        redirect: _featureRedirect(
            (store) => store.enableExpenses,
            AppPaths.home,
            FeatureNames.expenses,
            [AppPermissions.screenExpenseDetails]),
        builder: (context, state) =>
            ExpenseDetailScreen(expenseId: state.pathParameters['id']),
      ),
      GoRoute(
        name: 'expensePayment',
        path: AppPaths.expensePayment,
        redirect: _featureRedirect(
            (store) => store.enableExpenses,
            AppPaths.home,
            FeatureNames.expenses,
            [AppPermissions.actionPaymentPayCreate]),
        builder: (context, state) {
          final extra = state.extra! as Map<String, dynamic>;
          final expense = extra['expense'] as ExpenseModel;
          return ExpensePaymentScreen(expense: expense);
        },
      ),
      GoRoute(
        name: 'resetPassword',
        path: AppPaths.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        name: 'productSalesReport',
        path: AppPaths.productSalesReport,
        builder: (context, state) => ProductSalesReportScreen(
          productId: state.pathParameters['productId'],
          productName: state.extra.toString(),
        ),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [AppPermissions.screenOrderList]),
      ),
      GoRoute(
        name: 'productHistory',
        path: AppPaths.productHistory,
        builder: (context, state) => ProductHistoryScreen(
          productId: state.pathParameters['productId'],
        ),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [
              AppPermissions.screenProductDetails
            ]),
      ),
      GoRoute(
        name: 'productDetails',
        path: AppPaths.productDetails,
        builder: (context, state) => ProductDetailsScreen(
          productId: state.pathParameters['productId'],
          productName: state.extra as String?,
        ),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [
              AppPermissions.screenProductDetails
            ]),
      ),
      GoRoute(
        name: 'cash',
        path: AppPaths.cash,
        redirect: _featureRedirect(
            (store) => store.enableCashTransactions,
            AppPaths.home,
            FeatureNames.cashTransactions,
            [AppPermissions.screenCashList]),
        builder: (context, state) => const CashInfoScreen(),
      ),
      GoRoute(
        name: 'createProductAttributes',
        path: AppPaths.createProductAttributes,
        redirect: _featureRedirect(
            (store) => store.enableProductAttributes,
            AppPaths.home,
            FeatureNames.productAttributes,
            [AppPermissions.actionProductCreate]),
        builder: (context, state) => const AttributeCreationScreen(),
      ),
      GoRoute(
        name: 'productForm',
        path: AppPaths.productForm,
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [
              AppPermissions.actionProductCreate,
              AppPermissions.actionProductEdit
            ]),
        builder: (context, state) {
          if (state.extra != null) {
            final productId = state.extra! as dynamic;
            return ProductFormScreen(productId: productId);
          }
          return const ProductFormScreen(productId: null);
        },
      ),
      GoRoute(
        name: 'incomeStatement',
        path: AppPaths.incomeStatement,
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state),
        builder: (context, state) => const IncomeStatementScreen(),
      ),
      GoRoute(
        name: 'reservations',
        path: AppPaths.reservations,
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [
              AppPermissions.screenProductReservationList
            ]),
        builder: (context, state) => const ReservationListScreen(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => const ReservationFormScreen(),
            redirect: (context, state) =>
                redirectIfUnauthenticatedOrMissingPermission(context, state,
                    requiredPermissionsOneOf: [
                  AppPermissions.actionProductReservationCreate
                ]),
          ),
          GoRoute(
              path: ':id',
              builder: (context, state) {
                final reservationId = state.pathParameters['id'];
                return ReservationDetailScreen(reservationId: reservationId!);
              },
              redirect: (context, state) =>
                  redirectIfUnauthenticatedOrMissingPermission(context, state,
                      requiredPermissionsOneOf: [
                        AppPermissions.screenProductReservationDetails
                      ]),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) {
                    final reservationId = state.pathParameters['id'];
                    return ReservationFormScreen(reservationId: reservationId);
                  },
                  redirect: (context, state) =>
                      redirectIfUnauthenticatedOrMissingPermission(
                          context, state, requiredPermissionsOneOf: [
                    AppPermissions.actionProductReservationEdit
                  ]),
                ),
              ]),
        ],
      ),
      GoRoute(
        name: 'productReservations',
        path: AppPaths.productReservations,
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [
              AppPermissions.screenProductReservationList
            ]),
        builder: (context, state) {
          final Map<String, dynamic>? extraData =
              state.extra as Map<String, dynamic>?;
          return ProductReservationsScreen(
            productId: extraData?['productId'],
            productName: extraData?['productName'],
          );
        },
      ),
      GoRoute(
        name: 'transformations',
        path: AppPaths.transformations,
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [
              AppPermissions.screenProductTransformationList
            ]),
        builder: (context, state) => const TransformationListScreen(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => const CreateTransformationScreen(),
            redirect: (context, state) =>
                redirectIfUnauthenticatedOrMissingPermission(context, state,
                    requiredPermissionsOneOf: [
                  AppPermissions.actionProductTransformationCreate
                ]),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final transformationId =
                  int.tryParse(state.pathParameters['id'] ?? '');
              if (transformationId == null) {
                return const NotFoundScreen(path: AppPaths.transformations);
              }
              return TransformationDetailScreen(
                  transformationId: transformationId);
            },
            redirect: (context, state) =>
                redirectIfUnauthenticatedOrMissingPermission(context, state,
                    requiredPermissionsOneOf: [
                  AppPermissions.screenProductTransformationDetails
                ]),
          ),
        ],
      ),
      GoRoute(
        name: 'purchase',
        path: AppPaths.purchase,
        builder: (context, state) => const PurchaseScreen(),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [AppPermissions.screenPurchaseList]),
      ),
      GoRoute(
        name: 'purchaseReport',
        path: AppPaths.purchaseReport,
        builder: (context, state) => const PurchaseReportScreen(),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(context, state,
                requiredPermissionsOneOf: [AppPermissions.screenPurchaseList]),
      ),
      GoRoute(
        name: 'returns',
        path: AppPaths.returns,
        redirect: _featureRedirect(
            (store) => store.enableReturns,
            AppPaths.home,
            FeatureNames.returns,
            [AppPermissions.screenReturnList]),
        builder: (context, state) => const ReturnListScreen(),
      ),
      GoRoute(
        name: 'returnForm',
        path: AppPaths.returnForm,
        redirect: _featureRedirect(
            (store) => store.enableReturns,
            AppPaths.home,
            FeatureNames.returns,
            [AppPermissions.actionReturnCreate]),
        builder: (context, state) => const ReturnScreen(),
      ),
      GoRoute(
        name: 'returnDetails',
        path: AppPaths.returnDetails,
        redirect: _featureRedirect(
            (store) => store.enableReturns,
            AppPaths.home,
            FeatureNames.returns,
            [AppPermissions.screenReturnDetails]),
        builder: (context, state) {
          final returnId = state.pathParameters['returnId']!;
          return ReturnDetailsScreen(returnId: returnId);
        },
      ),
      GoRoute(
        name: 'accessDenied',
        path: AppPaths.accessDenied,
        builder: (context, state) => const AccessDeniedScreen(),
      ),
      GoRoute(
        name: 'adminUserListForPermissions',
        path: AppPaths.adminUserListForPermissions,
        builder: (context, state) => const UserListForPermissionsScreen(),
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(
          context,
          state,
          requiredPermissionsOneOf: [
            AppPermissions.screenUserList,
            AppPermissions.actionUserPermissionsEdit
          ],
        ),
      ),
      GoRoute(
        name: 'adminEditUserPermissions',
        path: AppPaths.adminEditUserPermissions,
        builder: (context, state) {
          final user = state.extra as UserListItemModel?;
          if (user == null) {
            return const NotFoundScreen();
          }
          return EditUserPermissionsScreen(user: user);
        },
        redirect: (context, state) =>
            redirectIfUnauthenticatedOrMissingPermission(
          context,
          state,
          requiredPermissionsOneOf: [AppPermissions.actionUserPermissionsEdit],
        ),
      ),
      // Adding explicit routes for checks if they were using different paths before,
      // but they are in AppPaths.
    ];

GoRouter createRouter(BuildContext context) {
  final router = GoRouter(
    navigatorKey: NavigationService.instance.navigatorKey,
    errorBuilder: (context, state) {
      return NotFoundScreen(path: state.uri.toString());
    },
    refreshListenable: Listenable.merge([
      Provider.of<AuthProvider>(context, listen: true),
      Provider.of<PermissionProvider>(context, listen: true),
      Provider.of<AppConfigProvider>(context, listen: true),
    ]),
    routes: appRoutes,
    redirect: (context, state) {
      try {
        final appConfigProvider =
            Provider.of<AppConfigProvider>(context, listen: false);
        if (appConfigProvider.updateRequired &&
            state.matchedLocation != AppPaths.update) {
          return AppPaths.update;
        }
      } catch (e) {
        // AppConfigProvider not available yet, continue with normal flow
        if (kDebugMode) {
          print('AppConfigProvider not available during redirect: $e');
        }
      }
      return redirectIfUnauthenticatedOrMissingPermission(context, state);
    },
  );
  NavigationService.instance.setRouter(router);
  return router;
}

String? Function(BuildContext, GoRouterState) _featureRedirect(
    bool Function(StoreModel store) featureCheck, String redirectTo,
    [String? featureName, List<String>? requiredPermissionsOneOf]) {
  return (context, state) {
    final store = UserManager.store;

    if (store == null) {
      return redirectIfUnauthenticatedOrMissingPermission(
        context,
        state,
        requiredPermissionsOneOf: requiredPermissionsOneOf,
      );
    }

    if (!featureCheck(store)) {
      if (featureName != null) {
        return '${AppPaths.featureDisabled}?featureName=${Uri.encodeComponent(featureName)}';
      }
      return redirectTo;
    }

    return redirectIfUnauthenticatedOrMissingPermission(
      context,
      state,
      requiredPermissionsOneOf: requiredPermissionsOneOf,
    );
  };
}

GoRoute _buildFeatureDisabledRoute() {
  return GoRoute(
    name: 'featureDisabled',
    path: AppPaths.featureDisabled,
    builder: (context, state) {
      final featureName = state.uri.queryParameters['feature'] ?? 'requested';
      return FeatureDisabledScreen(featureName: featureName);
    },
  );
}
