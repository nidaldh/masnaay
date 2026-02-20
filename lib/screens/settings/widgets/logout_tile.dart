import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:provider/provider.dart';

class LogoutTile extends StatelessWidget {
  const LogoutTile({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: Sizes.elevation_2,
      margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8.r),
      ),
      child: ListTile(
        leading: Icon(
          Icons.logout,
          color: theme.colorScheme.error,
          size: Sizes.iconSize_24.sp,
        ),
        title: Text(
          'logout'.tr(),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          'logoutFromYourAccount'.tr(),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: Sizes.iconSize_16.sp,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        onTap: () async {
          final auth = Provider.of<AuthProvider>(context, listen: false);
          await auth.logout(context);
        },
      ),
    );
  }
}
