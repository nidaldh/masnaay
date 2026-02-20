import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/settings/layouts/app_settings_mobile_layout.dart';
import 'package:mahaly/screens/settings/layouts/app_settings_desktop_layout.dart';

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'settings'.tr(),
      body: ResponsiveBuilder(
        mobileBuilder: (context) => const AppSettingsMobileLayout(),
        desktopBuilder: (context) => const AppSettingsDesktopLayout(),
      ),
    );
  }
}
