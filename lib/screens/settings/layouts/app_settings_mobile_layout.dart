import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/settings/widgets/currency_selector_tile.dart';
import 'package:mahaly/screens/settings/widgets/logout_tile.dart';

class AppSettingsMobileLayout extends StatelessWidget {
  const AppSettingsMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_8.w,
        vertical: Sizes.paddingAll_16.h,
      ),
      children: [
        _buildSectionHeader(theme, 'currency'.tr()),
        const CurrencySelectorTile(),
        SizedBox(height: Sizes.height_24.h),
        _buildSectionHeader(theme, 'actions'.tr()),
        const LogoutTile(),
      ],
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: Sizes.paddingAll_8.h),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
