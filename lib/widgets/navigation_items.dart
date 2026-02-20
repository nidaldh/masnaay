import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/router.dart';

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
  return [
    // Quick Actions Section
    NavigationSection(title: 'عمليات سريعة', icon: Icons.flash_on),
    NavigationItem(
        icon: Icons.point_of_sale, title: 'addSale'.tr(), route: '/sales'),
    NavigationItem(
        icon: Icons.contact_page,
        title: 'addPayment'.tr(),
        route: '/add-contact-payment'),
    NavigationItem(
        icon: Icons.shopping_basket_outlined,
        title: 'addPurchase'.tr(),
        route: '/purchase'),

    // Management Section
    NavigationSection(
        title: 'management'.tr(), icon: Icons.admin_panel_settings),
    NavigationItem(
        icon: Icons.dashboard, title: 'main_report'.tr(), route: '/dashboard'),
    NavigationExpandable(
      title: 'reports'.tr(),
      icon: Icons.assessment,
      key: 'reports',
      children: [
        NavigationItem(
            icon: Icons.insert_chart,
            title: 'salesReport'.tr(),
            route: '/sales-report',
            indent: true),
        NavigationItem(
            icon: Icons.inventory,
            title: 'productSalesReport'.tr(),
            route: '/products-sales-report',
            indent: true),
      ],
    ),
    if (store?.enableProductAttributes == true)
      NavigationItem(
          icon: Icons.edit_attributes_outlined,
          title: 'productAttributesManagement'.tr(),
          route: '/create-product-attributes'),

    if (store?.enableWarehouse == true)
      NavigationItem(
          icon: Icons.warehouse, title: 'warehouse'.tr(), route: '/warehouse'),

    NavigationSection(title: 'operations'.tr(), icon: Icons.work),
    NavigationExpandable(
      title: 'dailyOperations'.tr(),
      icon: Icons.calendar_today,
      key: 'operations',
      children: [
        if (store?.enableCustomers == true)
          NavigationItem(
              icon: Icons.people,
              title: 'customers'.tr(),
              route: '/customers',
              indent: true),
        if (store?.enableExpenses == true)
          NavigationItem(
              icon: Icons.receipt_long,
              title: 'expenses'.tr(),
              route: '/expenses',
              indent: true),
        if (store?.enableVendors == true)
          NavigationItem(
              icon: Icons.business,
              title: 'vendors'.tr(),
              route: '/vendors',
              indent: true),
        if (store?.enableProductTransformation == true)
          NavigationItem(
              icon: Icons.sync_alt,
              title: 'productTransformations'.tr(),
              route: '/transformations',
              indent: true),
        if (store?.enableReservation == true) ...[
          NavigationItem(
              icon: Icons.event_available,
              title: 'reservations'.tr(),
              route: '/reservations',
              indent: true),
          NavigationItem(
              icon: Icons.search,
              title: 'productReservations'.tr(),
              route: '/product-reservations',
              indent: true),
        ],
      ],
    ),
    if (store?.enableChecks == true) ...[
      NavigationItem(
          icon: Icons.move_to_inbox_rounded,
          title: 'receivableChecks'.tr(),
          route: '/receivable-checks'),
      NavigationItem(
          icon: Icons.outbox_sharp,
          title: 'payableChecks'.tr(),
          route: '/payable-checks'),
    ],
    if (store?.enableCashTransactions == true) ...[
      NavigationItem(
          icon: Icons.money, title: 'cashReport'.tr(), route: '/cash'),
      NavigationItem(
          icon: Icons.money_outlined,
          title: 'profitLossStatement'.tr(),
          route: '/income-statement'),
    ],
    // Logout and other items can be added at the end in the UI
  ];
}
