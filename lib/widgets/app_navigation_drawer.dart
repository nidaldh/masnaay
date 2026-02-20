import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/auth_controller.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                DrawerHeader(
                  decoration: const BoxDecoration(color: Colors.blueGrey),
                  curve: Curves.easeInOut,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: Sizes.height_10),
                      Text(
                        UserManager.store?.storeName ?? '',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Sizes.textSize_24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        UserManager.user?.mobileNumber ?? '',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: Sizes.textSize_16,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_16,
                    vertical: Sizes.paddingAll_8,
                  ),
                  child: Text(
                    'إدارة',
                    style: TextStyle(
                      fontSize: Sizes.textSize_18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.dashboard,
                      color: Colors.blueGrey, size: Sizes.iconSize_20),
                  title: Text('التقرير الشامل',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    router.push('/dashboard');
                  },
                ),
                ListTile(
                  leading: Icon(Icons.assessment,
                      color: Colors.blueGrey, size: Sizes.iconSize_20),
                  title: Text('تقرير المبيعات',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    router.push('/sales-report');
                  },
                ),
                ListTile(
                  leading: Icon(Icons.assessment,
                      color: Colors.blueGrey, size: Sizes.iconSize_20),
                  title: Text('تقرير المبيعات للمنتجات',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    router.push('/products-sales-report');
                  },
                ),
                if (UserManager.store!.storeType == StoreType.carWash) ...[
                  Divider(thickness: Sizes.size_1, color: Colors.grey),
                  ListTile(
                    leading: Icon(Icons.warehouse,
                        color: Colors.blueGrey, size: Sizes.iconSize_20),
                    title: Text('البضاعة',
                        style: TextStyle(fontSize: Sizes.textSize_16)),
                    onTap: () {
                      router.push('/car-wash-products');
                    },
                  ),
                ],
                if (UserManager.store!.storeType == StoreType.restaurant) ...[
                  Divider(thickness: Sizes.size_1, color: Colors.grey),
                  ListTile(
                    leading: Icon(Icons.warehouse,
                        color: Colors.blueGrey, size: Sizes.iconSize_20),
                    title: Text('البضاعة',
                        style: TextStyle(fontSize: Sizes.textSize_16)),
                    onTap: () {
                      router.push('/resto-products');
                    },
                  ),
                ],
                if (UserManager.store!.storeType ==
                    StoreType.tiresAndRepairs) ...[
                  Divider(thickness: Sizes.size_1, color: Colors.grey),
                  ListTile(
                    leading: Icon(Icons.warehouse,
                        color: Colors.blueGrey, size: Sizes.iconSize_20),
                    title: Text('المخزن',
                        style: TextStyle(fontSize: Sizes.textSize_16)),
                    onTap: () {
                      router.push('/warehouse');
                    },
                  ),
                ],
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_16,
                    vertical: Sizes.paddingAll_8,
                  ),
                  child: Text(
                    'عمليات',
                    style: TextStyle(
                      fontSize: Sizes.textSize_18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.people,
                      color: Colors.blueGrey, size: Sizes.iconSize_20),
                  title: Text('الزبائن',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    router.push('/customers');
                  },
                ),
                ListTile(
                  leading: Icon(Icons.receipt_long,
                      color: Colors.blueGrey, size: Sizes.iconSize_20),
                  title: Text('المصاريف',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    router.push('/expenses');
                  },
                ),
                ListTile(
                  leading: Icon(Icons.receipt_long,
                      color: Colors.blueGrey, size: Sizes.iconSize_20),
                  title: Text('الموردين',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    router.push('/vendors');
                  },
                ),
                ListTile(
                  leading: Icon(Icons.move_to_inbox_rounded,
                      color: Colors.blueGrey, size: Sizes.iconSize_20),
                  title: Text('الشيكات الواردة',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    router.push('/receivable-checks');
                  },
                ),
                //payable-checks
                ListTile(
                  leading: Icon(Icons.outbox_sharp,
                      color: Colors.blueGrey, size: Sizes.iconSize_20),
                  title: Text('الشيكات الصادرة',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    router.push('/payable-checks');
                  },
                ),
                ListTile(
                  leading: Icon(Icons.receipt_long,
                      color: Colors.blueGrey, size: Sizes.iconSize_20),
                  title: Text('تقرير الكاش',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    router.push('/cash');
                  },
                ),
                Divider(thickness: Sizes.size_1, color: Colors.grey),
                ListTile(
                  leading: Icon(Icons.logout,
                      color: Colors.redAccent, size: Sizes.iconSize_20),
                  title: Text('تسجيل الخروج',
                      style: TextStyle(fontSize: Sizes.textSize_16)),
                  onTap: () {
                    _showLogoutConfirmationDialog(context);
                  },
                ),
              ],
            ),
          ),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return Text('Failed to load version info');
              } else {
                final packageInfo = snapshot.data!;
                return Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  child: Text(
                    'Version: ${packageInfo.version} (Build ${packageInfo.buildNumber})',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('تأكيد تسجيل الخروج',
              style: TextStyle(fontSize: Sizes.textSize_18)),
          content: Text('هل أنت متأكد أنك تريد تسجيل الخروج؟',
              style: TextStyle(fontSize: Sizes.textSize_16)),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child:
                  Text('إلغاء', style: TextStyle(fontSize: Sizes.textSize_16)),
            ),
            ElevatedButton(
              onPressed: () {
                final authController = Get.put(AuthController());
                authController.signOut();
                Navigator.of(context).pop();
              },
              child: Text('تسجيل الخروج',
                  style: TextStyle(fontSize: Sizes.textSize_16)),
            ),
          ],
        );
      },
    );
  }
}
