import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
// Removed router import as it's no longer used for navigation here.
// import 'package:mahaly/const/router.dart';
// Removed unused imports:
// import 'package:mahaly/providers/permission_provider.dart';
// import 'package:mahaly/utils/user_manager.dart';
// import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // The logic for checking user status, initializing permissions, and navigating
  // will now be primarily handled by the GoRouter's redirect and refresh listenables,
  // driven by AuthProvider and PermissionProvider.

  @override
  void initState() {
    super.initState();
    // Removed Future.delayed and navigateTo call.
    // The router will handle navigation away from '/' once initialization is complete.
    Future.delayed(Duration(seconds: 1), () {
      navigateTo('/home', forceGo: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      // Made Scaffold const
      body: Center(
        child: Image(
          image: AssetImage('assets/image/icon.png'),
        ),
      ),
    );
  }
}
