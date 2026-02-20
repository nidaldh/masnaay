import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/providers/dashboard_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/dashboard/widgets/dashboard_error_view.dart';
import 'package:mahaly/screens/dashboard/widgets/dashboard_loading_shimmer.dart';
import 'package:mahaly/screens/dashboard/layouts/dashboard_mobile_layout.dart';
import 'package:mahaly/screens/dashboard/layouts/dashboard_desktop_layout.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:easy_localization/easy_localization.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;
  late StoreModel storeModel;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeInAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    // Initialize store model
    storeModel = UserManager.store!;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardProvider()..loadDashboard(),
      child: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          // Start animation when data is loaded
          if (provider.dashboardData != null && !provider.isLoading) {
            _controller.forward(from: 0.0);
          }

          return BaseScreen(
            title: 'mainReport'.tr(),
            paddingTop: false,
            paddingBottom: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: provider.isLoading ? null : () => provider.refresh(),
                tooltip: 'common.refresh'.tr(),
              ),
            ],
            body: _buildBody(provider),
          );
        },
      ),
    );
  }

  Widget _buildBody(DashboardProvider provider) {
    if (provider.isLoading) {
      return ResponsiveBuilder(
        mobileBuilder: (context) =>
            const DashboardLoadingShimmer(isDesktop: false),
        desktopBuilder: (context) =>
            const DashboardLoadingShimmer(isDesktop: true),
      );
    }

    if (provider.isError) {
      return DashboardErrorView(
        errorMessage: 'dashboard.loadFailed'.tr(),
        onRetry: () => provider.refresh(),
      );
    }

    return ResponsiveBuilder(
      mobileBuilder: (context) => DashboardMobileLayout(
        dashboardData: provider.dashboardData,
        storeModel: storeModel,
        fadeInAnimation: _fadeInAnimation,
        onRefresh: () => provider.refresh(),
      ),
      desktopBuilder: (context) => DashboardDesktopLayout(
        dashboardData: provider.dashboardData,
        storeModel: storeModel,
        fadeInAnimation: _fadeInAnimation,
        onRefresh: () => provider.refresh(),
      ),
    );
  }
}
