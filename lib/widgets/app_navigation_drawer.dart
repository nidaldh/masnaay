import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/auth_controller.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/screens/car_wash/car_wash_product_list_screen.dart';
import 'package:mahaly/screens/customer/customer_screen.dart';
import 'package:mahaly/screens/expenses/expense_list_screen.dart';
import 'package:mahaly/screens/resto/resto_product_list_screen.dart';
import 'package:mahaly/screens/sales_report_screen.dart';
import 'package:mahaly/screens/warehouse_screen.dart';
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
                      const SizedBox(height: 10),
                      Text(
                        UserManager.store?.storeName ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        UserManager.user?.mobileNumber ?? '',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text(
                    'إدارة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.assessment, color: Colors.blueGrey),
                  title: const Text('تقرير المبيعات',
                      style: TextStyle(fontSize: 16)),
                  onTap: () {
                    Get.to(() => const SalesReportScreen());
                  },
                ),
                if (UserManager.store!.storeType == StoreType.carWash) ...[
                  const Divider(thickness: 1, color: Colors.grey),
                  ListTile(
                    leading:
                        const Icon(Icons.warehouse, color: Colors.blueGrey),
                    title:
                        const Text('البضاعة', style: TextStyle(fontSize: 16)),
                    onTap: () {
                      Get.to(() => const CarWashProductListScreen());
                    },
                  ),
                ],
                if (
                    UserManager.store!.storeType == StoreType.restaurant) ...[
                  const Divider(thickness: 1, color: Colors.grey),
                  ListTile(
                    leading:
                        const Icon(Icons.warehouse, color: Colors.blueGrey),
                    title:
                        const Text('البضاعة', style: TextStyle(fontSize: 16)),
                    onTap: () {
                      Get.to(() => const RestaurantProductListScreen());
                    },
                  ),
                ],
                if (UserManager.store!.storeType ==
                    StoreType.tiresAndRepairs) ...[
                  const Divider(thickness: 1, color: Colors.grey),
                  ListTile(
                    leading:
                        const Icon(Icons.warehouse, color: Colors.blueGrey),
                    title: const Text('المخزن', style: TextStyle(fontSize: 16)),
                    onTap: () {
                      Get.to(() => const WarehouseScreen());
                    },
                  ),
                ],
                const Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text(
                    'عمليات',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.people, color: Colors.blueGrey),
                  title: const Text('الزبائن', style: TextStyle(fontSize: 16)),
                  onTap: () {
                    Get.to(() => CustomerListScreen());
                  },
                ),
                ListTile(
                  leading:
                      const Icon(Icons.receipt_long, color: Colors.blueGrey),
                  title: const Text('المصاريف', style: TextStyle(fontSize: 16)),
                  onTap: () {
                    Get.to(() => const ExpenseListScreen());
                  },
                ),
                const Divider(thickness: 1, color: Colors.grey),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text('تسجيل الخروج',
                      style: TextStyle(fontSize: 16)),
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
                return const CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return const Text('Failed to load version info');
              } else {
                final packageInfo = snapshot.data!;
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Version: ${packageInfo.version} (Build ${packageInfo.buildNumber})',
                    style: const TextStyle(color: Colors.grey),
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
          title: const Text('تأكيد تسجيل الخروج'),
          content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final authController = Get.put(AuthController());
                authController.signOut();
                Navigator.of(context).pop();
              },
              child: const Text('تسجيل الخروج'),
            ),
          ],
        );
      },
    );
  }
}
