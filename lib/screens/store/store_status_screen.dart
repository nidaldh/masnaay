import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/screens/store/layouts/store_status_mobile_layout.dart';
import 'package:mahaly/screens/store/layouts/store_status_desktop_layout.dart';

class StoreStatusScreen extends StatelessWidget {
  const StoreStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'storeStatusTitle'.tr(),
      showHomeButton: false,
      body: ResponsiveBuilder(
        mobileBuilder: (context) => const StoreStatusMobileLayout(),
        desktopBuilder: (context) => const StoreStatusDesktopLayout(),
      ),
    );
  }
}
