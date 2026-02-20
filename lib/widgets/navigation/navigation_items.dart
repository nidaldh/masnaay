import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:provider/provider.dart';

// =====================
// Navigation Model Types
// =====================
abstract class NavigationEntry {}

class NavigationSection extends NavigationEntry {
  final String title;
  final IconData icon;

  NavigationSection({required this.title, required this.icon});
}

class NavigationExpandable extends NavigationEntry {
  final String title;
  final IconData icon;
  final List<NavigationItem> children;
  final String key;

  NavigationExpandable({
    required this.title,
    required this.icon,
    required this.children,
    required this.key,
  });
}

class NavigationItem extends NavigationEntry {
  final IconData icon;
  final String title;
  final String? route;
  final Color? color;
  final bool indent;
  final Function()? onTap;

  NavigationItem({
    required this.icon,
    required this.title,
    this.route,
    this.color,
    this.indent = false,
    this.onTap,
  });
}

// =====================
// Navigation Entries Builder
// =====================
List<NavigationEntry> getNavigationEntries({
  required dynamic store,
  required BuildContext context,
}) {
  final permissionProvider =
      Provider.of<PermissionProvider>(context, listen: false);

  return [
    ..._buildQuickActionsSection(store, permissionProvider),
    ..._buildDashboardAndReportsSection(permissionProvider, store),
    ..._buildOperationsSection(store, permissionProvider),
    ..._buildFinancialSection(store, permissionProvider),
    ..._buildManagementSection(store, permissionProvider),
  ];
}

// =====================
// Helper Functions for Building Navigation Sections
// =====================

/// Helper to build conditional children for NavigationExpandable
List<NavigationItem> _buildConditionalChildren(List<NavigationItem?> items) {
  return items.where((item) => item != null).cast<NavigationItem>().toList();
}

/// Helper to create expandable navigation if children exist
List<NavigationEntry> _buildExpandableIfNotEmpty({
  required String title,
  required IconData icon,
  required String key,
  required List<NavigationItem> children,
}) {
  if (children.isNotEmpty) {
    return [
      NavigationExpandable(
        title: title,
        icon: icon,
        key: key,
        children: children,
      ),
    ];
  }
  return [];
}

/// Build Quick Actions Section
List<NavigationEntry> _buildQuickActionsSection(
    StoreModel? store, PermissionProvider permissionProvider) {
  final entries = <NavigationEntry>[
    NavigationSection(title: 'عمليات سريعة', icon: Icons.flash_on),
  ];

  if (permissionProvider.hasPermission(AppPermissions.actionOrderCreate)) {
    entries.add(NavigationItem(
      icon: Icons.point_of_sale,
      title: 'addSale'.tr(),
      route: AppPaths.sales,
    ));
  }

  if (permissionProvider.hasAnyPermission([
    AppPermissions.actionPaymentReceiveCreate,
    AppPermissions.actionPaymentPayCreate
  ])) {
    entries.add(NavigationItem(
      icon: Icons.contact_page,
      title: 'addPayment'.tr(),
      route: AppPaths.addPayment,
    ));
  }

  if (store?.enableVendors == true &&
      permissionProvider.hasPermission(AppPermissions.actionPurchaseCreate)) {
    entries.add(NavigationItem(
      icon: Icons.shopping_basket_outlined,
      title: 'addPurchase'.tr(),
      route: AppPaths.purchase,
    ));
  }

  if (store?.enableReturns == true &&
      permissionProvider.hasPermission(AppPermissions.actionReturnCreate)) {
    entries.add(NavigationItem(
      icon: Icons.keyboard_return,
      title: 'addReturn'.tr(),
      route: AppPaths.returnForm,
    ));
  }

  if (store?.enableContactVisit == true) {
    entries.add(NavigationItem(
      icon: Icons.event_note,
      title: 'addVisit'.tr(),
      route: AppPaths.addVisit,
    ));
  }

  return entries;
}

/// Build Dashboard and Reports Section
List<NavigationEntry> _buildDashboardAndReportsSection(
    PermissionProvider permissionProvider, StoreModel store) {
  final entries = <NavigationEntry>[
    NavigationSection(title: 'dashboardAndReports'.tr(), icon: Icons.analytics),
  ];

  // Dashboard
  if (permissionProvider.hasPermission(AppPermissions.screenDashboardView)) {
    entries.add(NavigationItem(
      icon: Icons.dashboard,
      title: 'mainReport'.tr(),
      route: AppPaths.dashboard,
    ));
  }

  // Reports expandable section
  final reportsChildren = _buildConditionalChildren([
    if (permissionProvider.hasPermission(AppPermissions.screenOrderList))
      NavigationItem(
        icon: Icons.insert_chart,
        title: 'salesReport'.tr(),
        route: AppPaths.salesReport,
        indent: true,
      ),
    if (permissionProvider.hasPermission(AppPermissions.screenPurchaseList) &&
        store.enableVendors == true)
      NavigationItem(
        icon: Icons.shopping_cart_checkout,
        title: 'purchaseReport'.tr(),
        route: AppPaths.purchaseReport,
        indent: true,
      ),
    if (permissionProvider.hasPermission(AppPermissions.screenOrderList))
      NavigationItem(
        icon: Icons.inventory,
        title: 'productSalesReport'.tr(),
        route: AppPaths.productsSalesReport,
        indent: true,
      ),
    if (store.enableContactVisit == true)
      NavigationItem(
        icon: Icons.event_note,
        title: 'visits'.tr(),
        route: AppPaths.visits,
        indent: true,
      ),
  ]);

  entries.addAll(_buildExpandableIfNotEmpty(
    title: 'reports'.tr(),
    icon: Icons.assessment,
    key: 'reports',
    children: reportsChildren,
  ));

  return entries;
}

/// Build Management Section
List<NavigationEntry> _buildManagementSection(
    dynamic store, PermissionProvider permissionProvider) {
  final entries = <NavigationEntry>[
    NavigationSection(
        title: 'management'.tr(), icon: Icons.admin_panel_settings),
  ];

  // Product Management expandable section
  final productManagementChildren = _buildConditionalChildren([
    if (store?.enableProductAttributes == true &&
        permissionProvider.hasPermission(
            AppPermissions.screenProductAttributesManagementView))
      NavigationItem(
        icon: Icons.edit_attributes_outlined,
        title: 'productAttributesManagement'.tr(),
        route: AppPaths.createProductAttributes,
        indent: true,
      ),
    if (store?.enableWarehouse == true &&
        permissionProvider.hasPermission(AppPermissions.screenWarehouseView))
      NavigationItem(
        icon: Icons.warehouse,
        title: 'warehouse'.tr(),
        route: AppPaths.warehouse,
        indent: true,
      ),
  ]);

  entries.addAll(_buildExpandableIfNotEmpty(
    title: 'productManagement'.tr(),
    icon: Icons.inventory_2,
    key: 'product_management',
    children: productManagementChildren,
  ));

  // User Management
  if (permissionProvider
      .hasPermission(AppPermissions.actionUserPermissionsEdit)) {
    entries.add(NavigationItem(
      icon: Icons.manage_accounts,
      title: 'userPermissionsManagementTitle'.tr(),
      route: AppPaths.adminUserListForPermissions,
    ));
  }

  return entries;
}

/// Build Operations Section
List<NavigationEntry> _buildOperationsSection(
    dynamic store, PermissionProvider permissionProvider) {
  final entries = <NavigationEntry>[
    NavigationSection(title: 'operations'.tr(), icon: Icons.work),
  ];

  // Daily Operations expandable section
  final dailyOperationsChildren = _buildConditionalChildren([
    if (store?.enableCustomers == true &&
        permissionProvider.hasPermission(AppPermissions.screenCustomerList))
      NavigationItem(
        icon: Icons.people,
        title: 'customers'.tr(),
        route: AppPaths.customers,
        indent: true,
      ),
    if (store?.enableVendors == true &&
        permissionProvider.hasPermission(AppPermissions.screenVendorList))
      NavigationItem(
        icon: Icons.business,
        title: 'vendors'.tr(),
        route: AppPaths.vendors,
        indent: true,
      ),
    if (store?.enableExpenses == true &&
        permissionProvider.hasPermission(AppPermissions.screenExpenseList))
      NavigationItem(
        icon: Icons.receipt_long,
        title: 'expenses'.tr(),
        route: AppPaths.expenses,
        indent: true,
      ),
    if (store?.enableProductTransformation == true &&
        permissionProvider
            .hasPermission(AppPermissions.screenProductTransformationList))
      NavigationItem(
        icon: Icons.sync_alt,
        title: 'productTransformations'.tr(),
        route: AppPaths.transformations,
        indent: true,
      ),
    if (store?.enableReturns == true &&
        permissionProvider.hasPermission(AppPermissions.screenReturnList))
      NavigationItem(
        icon: Icons.keyboard_return,
        title: 'returns'.tr(),
        route: AppPaths.returns,
        indent: true,
      ),
  ]);

  entries.addAll(_buildExpandableIfNotEmpty(
    title: 'dailyOperations'.tr(),
    icon: Icons.calendar_today,
    key: 'daily_operations',
    children: dailyOperationsChildren,
  ));

  // Reservations expandable section
  final reservationsChildren = _buildConditionalChildren([
    if (store?.enableReservation == true &&
        permissionProvider
            .hasPermission(AppPermissions.screenProductReservationList))
      NavigationItem(
        icon: Icons.event_available,
        title: 'reservations'.tr(),
        route: AppPaths.reservations,
        indent: true,
      ),
    if (store?.enableReservation == true &&
        permissionProvider
            .hasPermission(AppPermissions.screenProductReservationList))
      NavigationItem(
        icon: Icons.search,
        title: 'productReservations'.tr(),
        route: AppPaths.productReservations,
        indent: true,
      ),
  ]);

  entries.addAll(_buildExpandableIfNotEmpty(
    title: 'reservations'.tr(),
    icon: Icons.event_note,
    key: 'reservations',
    children: reservationsChildren,
  ));

  return entries;
}

/// Build Financial Section
List<NavigationEntry> _buildFinancialSection(
    dynamic store, PermissionProvider permissionProvider) {
  final entries = <NavigationEntry>[
    NavigationSection(title: 'financial'.tr(), icon: Icons.account_balance),
  ];

  // Checks Management expandable section
  final checksChildren = _buildConditionalChildren([
    if (store?.enableChecks == true &&
        permissionProvider
            .hasPermission(AppPermissions.screenCheckReceivableList))
      NavigationItem(
        icon: Icons.move_to_inbox_rounded,
        title: 'receivableChecks'.tr(),
        route: AppPaths.receivableChecks,
        indent: true,
      ),
    if (store?.enableChecks == true &&
        permissionProvider.hasPermission(AppPermissions.screenCheckPayableList))
      NavigationItem(
        icon: Icons.outbox_sharp,
        title: 'payableChecks'.tr(),
        route: AppPaths.payableChecks,
        indent: true,
      ),
  ]);

  entries.addAll(_buildExpandableIfNotEmpty(
    title: 'checksManagement'.tr(),
    icon: Icons.receipt,
    key: 'checks_management',
    children: checksChildren,
  ));

  // Financial Reports expandable section
  final financialReportsChildren = _buildConditionalChildren([
    if (store?.enableCashTransactions == true &&
        permissionProvider.hasPermission(AppPermissions.screenCashList))
      NavigationItem(
        icon: Icons.money,
        title: 'cashReport'.tr(),
        route: AppPaths.cash,
        indent: true,
      ),
    if (store?.enableCashTransactions == true &&
        permissionProvider
            .hasPermission(AppPermissions.screenProfitLossStatementView))
      NavigationItem(
        icon: Icons.money_outlined,
        title: 'profitLossStatement'.tr(),
        route: AppPaths.incomeStatement,
        indent: true,
      ),
  ]);

  entries.addAll(_buildExpandableIfNotEmpty(
    title: 'financialReports'.tr(),
    icon: Icons.monetization_on,
    key: 'financial_reports',
    children: financialReportsChildren,
  ));

  // Payment Methods Management
  entries.add(NavigationItem(
    icon: Icons.payment,
    title: 'managePaymentMethods'.tr(),
    route: AppPaths.paymentMethods,
  ));

  return entries;
}
