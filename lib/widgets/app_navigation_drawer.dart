import 'package:flutter/material.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

class AppNavigationDrawer extends StatefulWidget {
  /// Controls whether to use permanent drawer for large screens
  final bool isPermanent;

  /// Custom width for the drawer, useful for desktop/web
  final double? customWidth;

  /// Whether to use compact mode for mobile
  final bool compactMode;

  /// Optional drawer key to control drawer state
  final Key? drawerKey;

  /// Controls whether the drawer should auto-adjust for screen size
  final bool autoAdjustForScreenSize;

  const AppNavigationDrawer({
    super.key,
    this.isPermanent = false,
    this.customWidth,
    this.compactMode = false,
    this.drawerKey,
    this.autoAdjustForScreenSize = true,
  });

  /// Static helper method to create a responsive drawer based on screen width
  static Widget responsive(BuildContext context, {Key? drawerKey}) {
    return AppNavigationDrawer(
      isPermanent: ResponsiveUtils.isLargeScreen(context),
      compactMode: ResponsiveUtils.shouldUseCompactLayout(context),
      drawerKey: drawerKey,
    );
  }

  /// Static helper method to create a desktop/tablet focused drawer
  static Widget desktop({double? customWidth, Key? drawerKey}) {
    return AppNavigationDrawer(
      isPermanent: true,
      customWidth: customWidth ?? Sizes.width_290,
      drawerKey: drawerKey,
    );
  }

  /// Static helper method to create a mobile-focused drawer
  static Widget mobile({bool compact = false, Key? drawerKey}) {
    return AppNavigationDrawer(
      isPermanent: false,
      compactMode: compact,
      drawerKey: drawerKey,
    );
  }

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

    // Auto-enable compact mode for very small screens
    final shouldUseCompactMode =
        widget.compactMode || ResponsiveUtils.shouldUseCompactLayout(context);

    // Decide on drawer type based on screen size and provided parameters
    if (widget.isPermanent && ResponsiveUtils.isLargeScreen(context)) {
      // Permanent drawer for desktop/tablet
      return _buildPermanentDrawer(store, theme, shouldUseCompactMode);
    } else {
      // Modal drawer for mobile or when not set to permanent
      return _buildModalDrawer(store, theme, shouldUseCompactMode);
    }
  }

  Widget _buildPermanentDrawer(
      dynamic store, ThemeData theme, bool compactMode) {
    // Use different drawer widths based on compact mode
    final drawerWidth = compactMode
        ? (widget.customWidth ??
            Sizes.width_80) // Narrow width for icon-only mode
        : (widget.customWidth ?? Sizes.width_290); // Default width

    return Material(
      elevation: Sizes.elevation_8,
      color: theme.drawerTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(Sizes.radius_20),
          bottomRight: Radius.circular(Sizes.radius_20),
        ),
      ),
      child: SizedBox(
        width: drawerWidth,
        child: Column(
          children: <Widget>[
            _buildHeader(theme),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                ),
                child: _buildDrawerContent(store, theme),
              ),
            ),
            _buildVersionInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildModalDrawer(dynamic store, ThemeData theme, bool compactMode) {
    // For modal drawer, we'll use the system's drawer width, but respect compact mode for content
    return Drawer(
      key: widget.drawerKey,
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
              child: _buildDrawerContent(store, theme),
            ),
          ),
          _buildVersionInfo(),
        ],
      ),
    );
  }

  Widget _buildDrawerContent(dynamic store, ThemeData theme) {
    return ListView(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      physics: const BouncingScrollPhysics(),
      children: <Widget>[
        _buildSectionHeader('إدارة', Icons.admin_panel_settings, theme),
        _buildNavItem(
          icon: Icons.dashboard,
          title: widget.compactMode ? '' : 'التقرير الشامل',
          route: '/dashboard',
          theme: theme,
        ),

        // Reports expandable section
        _buildExpandableSection(
          title: widget.compactMode ? '' : 'تقارير',
          icon: Icons.assessment,
          isExpanded: _isReportsExpanded,
          onTap: () => setState(() => _isReportsExpanded = !_isReportsExpanded),
          children: [
            _buildNavItem(
              icon: Icons.insert_chart,
              title: widget.compactMode ? '' : 'تقرير المبيعات',
              route: '/sales-report',
              theme: theme,
              indent: true,
            ),
            _buildNavItem(
              icon: Icons.inventory,
              title: widget.compactMode ? '' : 'تقرير المبيعات للمنتجات',
              route: '/products-sales-report',
              theme: theme,
              indent: true,
            ),
          ],
        ),

        if (store?.enableProductAttributes == true)
          _buildNavItem(
            icon: Icons.edit_attributes_outlined,
            title: widget.compactMode ? '' : 'إدارة الخصائص',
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
            title: widget.compactMode ? '' : 'البضاعة',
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
            title: widget.compactMode ? '' : 'المخزن',
            route: '/warehouse',
            theme: theme,
          ),
        ],

        _buildSectionHeader('عمليات', Icons.work, theme),

        // Operations expandable section
        _buildExpandableSection(
          title: widget.compactMode ? '' : 'العمليات اليومية',
          icon: Icons.calendar_today,
          isExpanded: _isOperationsExpanded,
          onTap: () =>
              setState(() => _isOperationsExpanded = !_isOperationsExpanded),
          children: [
            if (store?.enableCustomers == true)
              _buildNavItem(
                icon: Icons.people,
                title: widget.compactMode ? '' : 'الزبائن',
                route: '/customers',
                theme: theme,
                indent: true,
              ),
            if (store?.enableExpenses == true)
              _buildNavItem(
                icon: Icons.receipt_long,
                title: widget.compactMode ? '' : 'المصاريف',
                route: '/expenses',
                theme: theme,
                indent: true,
              ),
            if (store?.enableVendors == true) // Keep vendors check separate
              _buildNavItem(
                icon: Icons.business,
                title: widget.compactMode ? '' : 'الموردين',
                route: '/vendors',
                theme: theme,
                indent: true,
              ),

            _buildNavItem(
              icon: Icons.contact_page,
              title: widget.compactMode ? '' : ' دفعات',
              route: '/add-contact-payment',
              theme: theme,
              indent: true,
            ),
            // Add New Purchase item here
            _buildNavItem(
              icon: Icons.shopping_basket_outlined,
              // Or other relevant icon
              title: widget.compactMode ? '' : 'فاتورة شراء',
              route: '/purchase',
              // Route to the new purchase screen
              theme: theme,
              indent: true,
            ),
            // Add Product Transformations item here
            if (store?.enableProductTransformation == true) // Added condition
              _buildNavItem(
                icon: Icons.sync_alt,
                // Icon for transformation
                title: widget.compactMode ? '' : 'تحويل المنتجات',
                // Title
                route: '/transformations',
                // Route to the list screen
                theme: theme,
                indent: true,
              ),
            //enable_reservation
            if (store?.enableReservation == true) ...[
              _buildNavItem(
                icon: Icons.event_available,
                // Corrected reservation item
                title: widget.compactMode ? '' : 'الحجوزات',
                route: '/reservations',
                theme: theme,
                indent: true,
              ),
              _buildNavItem(
                // Corrected product reservation item
                icon: Icons.search,
                title: widget.compactMode ? '' : 'حجوزات المنتجات',
                route: '/product-reservations',
                theme: theme,
                indent: true,
              ),
            ],
          ],
        ),

        if (store?.enableChecks == true) ...[
          _buildNavItem(
            icon: Icons.move_to_inbox_rounded,
            title: widget.compactMode ? '' : 'الشيكات الواردة',
            route: '/receivable-checks',
            theme: theme,
          ),
          _buildNavItem(
            icon: Icons.outbox_sharp,
            title: widget.compactMode ? '' : 'الشيكات الصادرة',
            route: '/payable-checks',
            theme: theme,
          ),
        ],

        if (store?.enableCashTransactions == true) ...[
          _buildNavItem(
            icon: Icons.money,
            title: widget.compactMode ? '' : 'تقرير الكاش',
            route: '/cash',
            theme: theme,
          ),
          _buildNavItem(
            icon: Icons.money_outlined,
            title: widget.compactMode ? '' : 'قائمة الارباح او الخسارة',
            route: '/income-statement',
            theme: theme,
          ),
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
          title: widget.compactMode ? '' : 'تسجيل الخروج',
          onTap: () => _showLogoutConfirmationDialog(context),
          color: Colors.redAccent,
          theme: theme,
        ),
      ],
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
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: Sizes.height_5),
                      Text(
                        UserManager.user?.name ?? '',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      Text(
                        UserManager.user?.mobileNumber ?? '',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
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
            style: theme.textTheme.titleMedium?.copyWith(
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
                    style: theme.textTheme.bodyMedium?.copyWith(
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
    final theme = Theme.of(context);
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
                    style: theme.textTheme.bodyMedium?.copyWith(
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
    final theme = Theme.of(context);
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
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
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
                  style:
                      theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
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
