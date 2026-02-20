import 'package:flutter/material.dart';
import 'package:mahaly/models/dashboard_model.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/dashboard/dashboard_error_view.dart';
import 'package:mahaly/screens/dashboard/dashboard_loading_shimmer.dart';
import 'package:mahaly/screens/dashboard/desktop_dashboard_view.dart';
import 'package:mahaly/screens/dashboard/mobile_dashboard_view.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/user_manager.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  bool isLoading = true;
  bool isError = false;
  String errorMessage = '';
  DashboardModel? dashboardData;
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

    fetchDashboardData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> fetchDashboardData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      isError = false;
    });

    try {
      final response = await ApiClient.get('/api/v1/dashboard');

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          dashboardData = DashboardModel.fromJson(response.data);
          isLoading = false;
        });
        _controller.forward(from: 0.0);
      } else {
        throw Exception(
            'Failed to load dashboard data: ${response.statusCode}');
      }
    } catch (e, s) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        isError = true;
        errorMessage = 'حدث خطأ أثناء تحميل البيانات. يرجى المحاولة مرة أخرى.';
      });
      debugPrint('Dashboard Error: $e\n$s');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize the store model
    storeModel = UserManager.store!;

    return BaseScreen(
      title: 'التقرير الشامل',
      paddingTop: false,
      paddingBottom: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: isLoading ? null : fetchDashboardData,
          tooltip: 'تحديث البيانات',
        ),
      ],
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return ResponsiveBuilder(
        mobileBuilder: (context) =>
            const DashboardLoadingShimmer(isDesktop: false),
        desktopBuilder: (context) =>
            const DashboardLoadingShimmer(isDesktop: true),
      );
    }

    if (isError) {
      return DashboardErrorView(
        errorMessage: errorMessage,
        onRetry: fetchDashboardData,
      );
    }

    return ResponsiveBuilder(
      mobileBuilder: (context) => MobileDashboardView(
        dashboardData: dashboardData,
        storeModel: storeModel,
        fadeInAnimation: _fadeInAnimation,
        onRefresh: fetchDashboardData,
      ),
      desktopBuilder: (context) => DesktopDashboardView(
        dashboardData: dashboardData,
        storeModel: storeModel,
        fadeInAnimation: _fadeInAnimation,
        onRefresh: fetchDashboardData,
      ),
    );
  }
}
