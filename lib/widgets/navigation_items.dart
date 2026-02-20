import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/router.dart';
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

  // Helper to build conditional children for NavigationExpandable
  List<NavigationItem> _buildConditionalChildren(List<NavigationItem?> items) {
    return items.where((item) => item != null).cast<NavigationItem>().toList();
  }

  return [
    // Quick Actions Section
    NavigationSection(title: 'عمليات سريعة', icon: Icons.flash_on),
    if (permissionProvider.hasPermission(AppPermissions.actionOrderCreate))
      NavigationItem(
          icon: Icons.point_of_sale, title: 'addSale'.tr(), route: '/sales'),
    if (permissionProvider.hasAnyPermission([
      AppPermissions.actionPaymentReceiveCreate,
      AppPermissions.actionPaymentPayCreate
    ]))
      NavigationItem(
          icon: Icons.contact_page,
          title: 'addPayment'.tr(),
          route: '/add-contact-payment'),
    if (permissionProvider.hasPermission(AppPermissions.actionPurchaseCreate))
      NavigationItem(
          icon: Icons.shopping_basket_outlined,
          title: 'addPurchase'.tr(),
          route: '/purchase'),

    // Management Section
    NavigationSection(
        title: 'management'.tr(), icon: Icons.admin_panel_settings),
    if (permissionProvider.hasPermission(AppPermissions.screenDashboardView))
      NavigationItem(
          icon: Icons.dashboard,
          title: 'main_report'.tr(),
          route: '/dashboard'),

    // Conditionally build "reports" expandable item
    ...() {
      final reportsChildren = _buildConditionalChildren([
        if (permissionProvider.hasPermission(AppPermissions.screenOrderList))
          NavigationItem(
              icon: Icons.insert_chart,
              title: 'salesReport'.tr(),
              route: '/sales-report',
              indent: true),
        if (permissionProvider.hasPermission(AppPermissions.screenOrderList))
          NavigationItem(
              icon: Icons.inventory,
              title: 'productSalesReport'.tr(),
              route: '/products-sales-report',
              indent: true),
      ]);
      if (reportsChildren.isNotEmpty) {
        return [
          NavigationExpandable(
            title: 'reports'.tr(),
            icon: Icons.assessment,
            key: 'reports',
            children: reportsChildren,
          ),
        ];
      }
      return [];
    }(),

    if (store?.enableProductAttributes == true &&
        permissionProvider.hasPermission(
            AppPermissions.screenProductAttributesManagementView))
      NavigationItem(
          icon: Icons.edit_attributes_outlined,
          title: 'productAttributesManagement'.tr(),
          route: '/create-product-attributes'),

    if (store?.enableWarehouse == true &&
        permissionProvider.hasPermission(AppPermissions.screenWarehouseView))
      NavigationItem(
          icon: Icons.warehouse, title: 'warehouse'.tr(), route: '/warehouse'),

    if (permissionProvider.hasPermission(AppPermissions
        .actionUserPermissionsEdit)) // Assuming screenUserList is covered by actionUserPermissionsEdit for nav visibility
      NavigationItem(
        icon: Icons.manage_accounts,
        title: 'user_permissions_management_title'.tr(),
        route: '/admin/user-list-for-permissions',
      ),

    NavigationSection(title: 'operations'.tr(), icon: Icons.work),

    // Conditionally build "dailyOperations" expandable item
    ...() {
      final operationsChildren = _buildConditionalChildren([
        if (store?.enableCustomers == true &&
            permissionProvider.hasPermission(AppPermissions.screenCustomerList))
          NavigationItem(
              icon: Icons.people,
              title: 'customers'.tr(),
              route: '/customers',
              indent: true),
        if (store?.enableExpenses == true &&
            permissionProvider.hasPermission(AppPermissions.screenExpenseList))
          NavigationItem(
              icon: Icons.receipt_long,
              title: 'expenses'.tr(),
              route: '/expenses',
              indent: true),
        if (store?.enableVendors == true &&
            permissionProvider.hasPermission(AppPermissions.screenVendorList))
          NavigationItem(
              icon: Icons.business,
              title: 'vendors'.tr(),
              route: '/vendors',
              indent: true),
        if (store?.enableProductTransformation == true &&
            permissionProvider
                .hasPermission(AppPermissions.screenProductTransformationList))
          NavigationItem(
              icon: Icons.sync_alt,
              title: 'productTransformations'.tr(),
              route: '/transformations',
              indent: true),
        if (store?.enableReservation == true &&
            permissionProvider.hasPermission(
                AppPermissions.screenProductReservationList)) ...[
          NavigationItem(
              icon: Icons.event_available,
              title: 'reservations'.tr(),
              route: '/reservations',
              indent: true),
          NavigationItem(
              // Assuming this also uses screenProductReservationList
              icon: Icons.search,
              title: 'productReservations'.tr(),
              route: '/product-reservations',
              indent: true),
        ],
      ]);
      if (operationsChildren.isNotEmpty) {
        return [
          NavigationExpandable(
            title: 'dailyOperations'.tr(),
            icon: Icons.calendar_today,
            key: 'operations',
            children: operationsChildren,
          ),
        ];
      }
      return [];
    }(),

    if (store?.enableChecks == true) ...[
      if (permissionProvider
          .hasPermission(AppPermissions.screenCheckReceivableList))
        NavigationItem(
            icon: Icons.move_to_inbox_rounded,
            title: 'receivableChecks'.tr(),
            route: '/receivable-checks'),
      if (permissionProvider
          .hasPermission(AppPermissions.screenCheckPayableList))
        NavigationItem(
            icon: Icons.outbox_sharp,
            title: 'payableChecks'.tr(),
            route: '/payable-checks'),
    ],
    if (store?.enableCashTransactions == true) ...[
      if (permissionProvider.hasPermission(AppPermissions.screenCashList))
        NavigationItem(
            icon: Icons.money, title: 'cashReport'.tr(), route: '/cash'),
      if (permissionProvider
          .hasPermission(AppPermissions.screenProfitLossStatementView))
        NavigationItem(
            icon: Icons.money_outlined,
            title: 'profitLossStatement'.tr(),
            route: '/income-statement'),
    ],
    // Logout and other items can be added at the end in the UI
  ];
}
