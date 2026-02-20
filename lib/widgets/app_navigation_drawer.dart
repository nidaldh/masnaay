import 'package:flutter/material.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

class AppNavigationDrawer extends StatefulWidget {
  const AppNavigationDrawer({super.key});

  @override
  State<AppNavigationDrawer> createState() => _AppNavigationDrawerState();
}

class _AppNavigationDrawerState extends State<AppNavigationDrawer> {
  String _currentRoute = '';
  bool _isReportsExpanded = true;
  bool _isOperationsExpanded = true;

  @override
  void initState() {
    super.initState();
    _updateCurrentRoute();
  }

  void _updateCurrentRoute() {
    // _currentRoute = router.location;
  }

  @override
  Widget build(BuildContext context) {
    final store = UserManager.store;
    final theme = Theme.of(context);

    return Drawer(
      elevation: Sizes.elevation_8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(Sizes.radius_20),
          bottomRight: Radius.circular(Sizes.radius_20),
        ),
      ),
      child: Column(
        children: <Widget>[
          _buildHeader(theme),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
                physics: const BouncingScrollPhysics(),
                children: <Widget>[
                  _buildSectionHeader(
                      'إدارة', Icons.admin_panel_settings, theme),
                  _buildNavItem(
                    icon: Icons.dashboard,
                    title: 'التقرير الشامل',
                    route: '/dashboard',
                    theme: theme,
                  ),

                  // Reports expandable section
                  _buildExpandableSection(
                    title: 'تقارير',
                    icon: Icons.assessment,
                    isExpanded: _isReportsExpanded,
                    onTap: () => setState(
                        () => _isReportsExpanded = !_isReportsExpanded),
                    children: [
                      _buildNavItem(
                        icon: Icons.insert_chart,
                        title: 'تقرير المبيعات',
                        route: '/sales-report',
                        theme: theme,
                        indent: true,
                      ),
                      _buildNavItem(
                        icon: Icons.inventory,
                        title: 'تقرير المبيعات للمنتجات',
                        route: '/products-sales-report',
                        theme: theme,
                        indent: true,
                      ),
                    ],
                  ),

                  if (store?.enableProductAttributes == true)
                    _buildNavItem(
                      icon: Icons.edit_attributes_outlined,
                      title: 'إدارة الخصائص',
                      route: '/create-product-attributes',
                      theme: theme,
                    ),

                  if (store?.storeType == StoreType.carWash ||
                      store?.storeType == StoreType.restaurant) ...[
                    Divider(
                      thickness: Sizes.size_1,
                      color: Colors.grey.withOpacity(0.3),
                      indent: Sizes.paddingAll_16,
                      endIndent: Sizes.paddingAll_16,
                    ),
                    _buildNavItem(
                      icon: Icons.shopping_cart,
                      title: 'البضاعة',
                      route: '/products-list',
                      theme: theme,
                    ),
                  ],

                  if (store?.enableWarehouse == true) ...[
                    Divider(
                      thickness: Sizes.size_1,
                      color: Colors.grey.withOpacity(0.3),
                      indent: Sizes.paddingAll_16,
                      endIndent: Sizes.paddingAll_16,
                    ),
                    _buildNavItem(
                      icon: Icons.warehouse,
                      title: 'المخزن',
                      route: '/warehouse',
                      theme: theme,
                    ),
                  ],

                  _buildSectionHeader('عمليات', Icons.work, theme),

                  // Operations expandable section
                  _buildExpandableSection(
                    title: 'العمليات اليومية',
                    icon: Icons.calendar_today,
                    isExpanded: _isOperationsExpanded,
                    onTap: () => setState(
                        () => _isOperationsExpanded = !_isOperationsExpanded),
                    children: [
                      if (store?.enableCustomers == true)
                        _buildNavItem(
                          icon: Icons.people,
                          title: 'الزبائن',
                          route: '/customers',
                          theme: theme,
                          indent: true,
                        ),
                      if (store?.enableExpenses == true)
                        _buildNavItem(
                          icon: Icons.receipt_long,
                          title: 'المصاريف',
                          route: '/expenses',
                          theme: theme,
                          indent: true,
                        ),
                      if (store?.enableVendors == true)
                        _buildNavItem(
                          icon: Icons.business,
                          title: 'الموردين',
                          route: '/vendors',
                          theme: theme,
                          indent: true,
                        ),
                    ],
                  ),

                  if (store?.enableChecks == true) ...[
                    _buildNavItem(
                      icon: Icons.move_to_inbox_rounded,
                      title: 'الشيكات الواردة',
                      route: '/receivable-checks',
                      theme: theme,
                    ),
                    _buildNavItem(
                      icon: Icons.outbox_sharp,
                      title: 'الشيكات الصادرة',
                      route: '/payable-checks',
                      theme: theme,
                    ),
                  ],

                  if (store?.enableCashTransactions == true)
                   ...[ _buildNavItem(
                      icon: Icons.money,
                      title: 'تقرير الكاش',
                      route: '/cash',
                      theme: theme,
                    ),
                     _buildNavItem(
                      icon: Icons.money_outlined,
                      title: 'قائمة الارباح او الخسارة',
                      route: '/income-statement',
                      theme: theme,),
                   ],

                  Divider(
                    thickness: Sizes.size_1,
                    color: Colors.grey.withOpacity(0.3),
                    indent: Sizes.paddingAll_16,
                    endIndent: Sizes.paddingAll_16,
                    height: Sizes.height_30,
                  ),

                  _buildNavItem(
                    icon: Icons.logout,
                    title: 'تسجيل الخروج',
                    onTap: () => _showLogoutConfirmationDialog(context),
                    color: Colors.redAccent,
                    theme: theme,
                  ),
                ],
              ),
            ),
          ),
          _buildVersionInfo(),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.primaryColor,
            theme.primaryColor.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: Sizes.height_10),
            Row(
              children: [
                SizedBox(width: Sizes.width_15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        UserManager.store?.storeName ?? '',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Sizes.textSize_18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: Sizes.height_5),
                      Text(
                        UserManager.user?.name ?? '',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: Sizes.textSize_16,
                        ),
                      ), Text(
                        UserManager.user?.mobileNumber ?? '',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: Sizes.textSize_16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_10),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.paddingAll_12,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: Sizes.iconSize_20,
            color: theme.primaryColor,
          ),
          SizedBox(width: Sizes.width_8),
          Text(
            title,
            style: TextStyle(
              fontSize: Sizes.textSize_16,
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    String? route,
    Function()? onTap,
    Color? color,
    bool indent = false,
    required ThemeData theme,
  }) {
    final isSelected = route != null && _currentRoute.startsWith(route);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ??
            () {
              if (route != null) {
                router.push(route);
                setState(() {
                  _currentRoute = route;
                });
              }
            },
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        splashColor: theme.primaryColor.withOpacity(0.1),
        highlightColor: theme.primaryColor.withOpacity(0.05),
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: Sizes.paddingAll_8,
            vertical: Sizes.paddingAll_3,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.primaryColor.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: Sizes.paddingAll_10,
              horizontal: indent ? Sizes.paddingAll_20 : Sizes.paddingAll_8,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: color ??
                      (isSelected ? theme.primaryColor : Colors.blueGrey),
                  size: Sizes.iconSize_20,
                ),
                SizedBox(width: Sizes.width_12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: color ??
                          (isSelected ? theme.primaryColor : Colors.black87),
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: Sizes.size_5,
                    height: Sizes.size_20,
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required IconData icon,
    required bool isExpanded,
    required Function() onTap,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Sizes.radius_10),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_16,
              vertical: Sizes.paddingAll_8,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: Sizes.iconSize_20,
                  color: Colors.blueGrey,
                ),
                SizedBox(width: Sizes.width_12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.blueGrey,
                  size: Sizes.iconSize_20,
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: Column(children: children),
          secondChild: const SizedBox(height: 0),
          crossFadeState:
              isExpanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }

  Widget _buildVersionInfo() {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_10,
        horizontal: Sizes.paddingAll_16,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(Sizes.radius_20),
        ),
      ),
      child: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: SizedBox(
                width: Sizes.size_20,
                height: Sizes.size_20,
                child: CircularProgressIndicator(strokeWidth: Sizes.size_5),
              ),
            );
          } else if (snapshot.hasError) {
            return Text(
              'Failed to load version info',
              style: TextStyle(color: Colors.grey, fontSize: Sizes.textSize_12),
            );
          } else {
            final packageInfo = snapshot.data!;
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline,
                    size: Sizes.iconSize_10, color: Colors.grey),
                SizedBox(width: Sizes.width_5),
                Text(
                  'Version: ${packageInfo.version} (${packageInfo.buildNumber})',
                  style: TextStyle(
                      color: Colors.grey, fontSize: Sizes.textSize_12),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_15),
          ),
          title: Row(
            children: [
              Icon(Icons.logout,
                  color: Colors.redAccent, size: Sizes.iconSize_20),
              SizedBox(width: Sizes.width_8),
              Text(
                'تأكيد تسجيل الخروج',
                style: TextStyle(fontSize: Sizes.textSize_18),
              ),
            ],
          ),
          content: Text(
            'هل أنت متأكد أنك تريد تسجيل الخروج؟',
            style: TextStyle(fontSize: Sizes.textSize_16),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child:
                  Text('إلغاء', style: TextStyle(fontSize: Sizes.textSize_16)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
              ),
              onPressed: () {
                final authProvider = Provider.of<AuthProvider>(
                  context,
                  listen: false,
                );
                authProvider.signOut();
                Navigator.of(context).pop();
              },
              child: Text(
                'تسجيل الخروج',
                style: TextStyle(
                  fontSize: Sizes.textSize_16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
