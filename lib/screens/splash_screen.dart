import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/token_manager.dart';
import 'package:mahaly/utils/user_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkUser();
  }

  void checkUser() async {
    final token = await TokenManager.getToken();
    if (token != null) {
      final user = await UserManager.getUser();
      if (user != null) {
        final store = await UserManager.getStore();
        if (store != null) {
          router.go('/home');
        } else {
          router.go('/create-store');
        }
      } else {
        router.go('/login');
      }
    } else {
      router.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image(
          image: const AssetImage('assets/image/icon.png'),
        ),
      ),
    );
  }
}
