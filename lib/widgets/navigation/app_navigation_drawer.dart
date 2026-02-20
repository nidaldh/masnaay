import 'package:flutter/material.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mahaly/widgets/navigation/navigation_items.dart';
import 'package:mahaly/widgets/navigation/navigation_list.dart';

class AppNavigationDrawer extends StatefulWidget {
  final bool isPermanent;
  final double? customWidth;
  final bool compactMode;
  final Key? drawerKey;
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
  // Track expansion state for all expandable navigation sections
  final Map<String, bool> _expandedStates = {
    'reports': true,
    'product_management': false,
    'daily_operations': false,
    'reservations': false,
    'checks_management': false,
    'financial_reports': false,
  };
  final store = UserManager.store;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
    dynamic store,
    ThemeData theme,
    bool compactMode,
  ) {
    final drawerWidth = compactMode
        ? (widget.customWidth ?? Sizes.width_80)
        : (widget.customWidth ?? Sizes.width_290);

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
              child: _buildDrawerContent(store, theme),
            ),
            _buildVersionInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildModalDrawer(
    dynamic store,
    ThemeData theme,
    bool compactMode,
  ) {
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

  Widget _buildDrawerContent(
    dynamic store,
    ThemeData theme,
  ) {
    final navigationEntries =
        getNavigationEntries(store: store, context: context);
    return NavigationList(
      entries: navigationEntries,
      expandedStates: _expandedStates, // Use the map here
      onToggleExpand: (key) {
        setState(() {
          // Toggle the state for the given key
          _expandedStates[key] = !(_expandedStates[key] ?? false);
        });
      },
      theme: theme,
      compactMode: widget.compactMode,
      extraWidgets: [
        Divider(
          thickness: Sizes.size_1,
          color: Colors.grey.withAlpha(30),
          indent: Sizes.paddingAll_16,
          endIndent: Sizes.paddingAll_16,
          height: Sizes.height_30,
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
            theme.primaryColor.withAlpha(70),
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
                          color: Colors.white.withAlpha(90),
                        ),
                      ),
                      Text(
                        UserManager.user?.mobileNumber ?? '',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withAlpha(90),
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

  Widget _buildVersionInfo() {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_10,
        horizontal: Sizes.paddingAll_16,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(5),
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
}
