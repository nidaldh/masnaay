import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/settings/widgets/currency_selector_tile.dart';
import 'package:mahaly/screens/settings/widgets/logout_tile.dart';

class AppSettingsDesktopLayout extends StatelessWidget {
  const AppSettingsDesktopLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(theme, 'currency'.tr()),
          const CurrencySelectorTile(),
          SizedBox(height: Sizes.height_32.h),
          _buildSectionHeader(theme, 'actions'.tr()),
          const LogoutTile(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: Sizes.paddingAll_12.h),
      child: Text(
        title,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
