import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/token_manager.dart';
import 'package:mahaly/screens/home/mobile_home_screen.dart';
import 'package:mahaly/screens/home/desktop_home_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  initState() {
    super.initState();
    checkUser();
    // Initialize any necessary data or state here
  }

  void checkUser() async {
    // Check if we have cached user data first
    final cachedUser = UserManager.user;
    final token = await TokenManager.getToken();
    
    // If no token and no cached user, navigate to splash
    if (token == null && cachedUser == null) {
      navigateTo('/', forceGo: true);
      return;
    }
    
    // Try to refresh user info
    try {
      final user = await UserManager.userInfo(forceRefresh: true);
      
      // Only navigate away if we're definitively not authenticated
      if (user == null && token == null) {
        navigateTo('/', forceGo: true);
        return;
      }
      
      // If we have user (cached or fresh), check store status
      if (user != null || cachedUser != null) {
        if (UserManager.store != null) {
          if (!UserManager.store!.status.isActive) {
            navigateTo('/store-status', forceGo: true);
          }
        }
        setState(() {});
      }
    } catch (e) {
      // Network error or other failure - use cached data if available
      if (cachedUser == null && token == null) {
        navigateTo('/', forceGo: true);
      } else {
        // Show error but don't navigate away if we have cached data
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (UserManager.store == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return ResponsiveBuilder(
      mobileBuilder: (context) => const MobileHomeScreen(),
      desktopBuilder: (context) => const DesktopHomeScreen(),
    );
  }
}
