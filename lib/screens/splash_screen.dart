import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/app_config_provider.dart';
import 'package:mahaly/utils/logger.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _updateCheckCompleted = false;

  // The logic for checking user status, initializing permissions, and navigating
  // will now be primarily handled by the GoRouter's redirect and refresh listenables,
  // driven by AuthProvider and PermissionProvider.

  @override
  void initState() {
    super.initState();
    // Schedule update check after build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performUpdateCheck();
    });
  }

  Future<void> _performUpdateCheck() async {
    if (_updateCheckCompleted) return;
    if (!kIsWeb) {
      try {
        final appConfigProvider =
            Provider.of<AppConfigProvider>(context, listen: false);
        await appConfigProvider.checkAppUpdate();
        _updateCheckCompleted = true;
      } catch (e) {
        // Handle error gracefully, continue with app flow
        Logger.error('Update check failed', 'splash', e);
        _updateCheckCompleted = true;
      }
    }

    // Navigate to home after update check is complete
    if (mounted) {
      Future.delayed(Duration(seconds: 1), () {
        if (mounted) {
          navigateTo('/home', forceGo: true);
        }
      });
    }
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
