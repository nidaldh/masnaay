import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';

class LogoutListTile extends StatelessWidget {
  final ThemeData theme;

  const LogoutListTile({super.key, required this.theme});

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_15),
          ),
          title: Row(
            children: [
              Icon(Icons.logout,
                  color: Colors.redAccent, size: Sizes.iconSize_20),
              SizedBox(width: Sizes.width_8),
              Text('confirmLogout'.tr(),
                  style: TextStyle(fontSize: Sizes.textSize_18)),
            ],
          ),
          content: Text('logoutConfirmationMessage'.tr(),
              style: TextStyle(fontSize: Sizes.textSize_16)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('cancel'.tr(),
                  style: TextStyle(fontSize: Sizes.textSize_16)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
              ),
              onPressed: () async {
                final authProvider =
                    Provider.of<AuthProvider>(context, listen: false);
                await authProvider.logout(context);
                Navigator.of(context).pop();
              },
              child: Text('logout'.tr(),
                  style: TextStyle(
                      fontSize: Sizes.textSize_16, color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final indicatorColor = theme.primaryColor;

    return InkWell(
      borderRadius: BorderRadius.circular(Sizes.radius_12),
      splashColor: indicatorColor.withAlpha(10),
      highlightColor: indicatorColor.withAlpha(5),
      onTap: () {
        _showLogoutDialog(context);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_5,
          horizontal: Sizes.paddingAll_12,
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: Sizes.size_30,
              margin: EdgeInsets.only(right: Sizes.paddingAll_10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
            ),
            SizedBox(width: Sizes.width_12),
            Expanded(
              child: Text(
                'logout'.tr(),
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
