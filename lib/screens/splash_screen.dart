import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/common.dart';
import 'package:mahaly/screens/create_store_screen.dart';
import 'package:mahaly/screens/home_screen.dart';
import 'package:mahaly/screens/login_screen.dart';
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
          Get.offAll(() => const HomeScreen());
        } else {
          Get.offAll(() => const CreateStoreScreen());
        }
      } else {
        Get.offAll(() => const LoginScreen());
      }
    } else {
      Get.offAll(() => const LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(
              image: AssetImage('assets/image/icon.png'),
              width: Get.width,
              height: Get.width ,
            ),
          ],
        ),
      ),
    );
  }
}
