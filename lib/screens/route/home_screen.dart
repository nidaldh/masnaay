import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/user_manager.dart';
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
    // checkUser();
    // Initialize any necessary data or state here
  }

  void checkUser() async {
    final user = await UserManager.userInfo();
    if (user != null) {
      await UserManager.getStore();
      setState(() {});
    } else {
      navigateTo('/', forceGo: true);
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
