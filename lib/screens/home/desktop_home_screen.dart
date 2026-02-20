import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/retail_shop/desktop_product_widget.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/navigation/app_navigation_drawer.dart';
import 'package:mahaly/widgets/common/protected_widget.dart';

/// Desktop layout for the HomeScreen
class DesktopHomeScreen extends StatefulWidget {
  const DesktopHomeScreen({super.key});

  @override
  State<DesktopHomeScreen> createState() => _DesktopHomeScreenState();
}

class _DesktopHomeScreenState extends State<DesktopHomeScreen> {
  final store = UserManager.store;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      title: '${store?.storeName}',
      drawer: AppNavigationDrawer(),
      body: Container(
        color: theme.colorScheme.surface,
        padding: ResponsiveUtils.getPaddingForScreenType(context),
        child: Column(
          spacing: Sizes.height_10,
          children: [
            Row(
              spacing: Sizes.width_10,
              children: [
                ProtectedWidget(
                  permissionKeys: [
                    AppPermissions.actionPaymentPayCreate,
                    AppPermissions.actionPaymentReceiveCreate,
                  ],
                  checkMode: PermissionCheckMode.hasAnyOf,
                  child: ElevatedButton(
                    onPressed: () {
                      navigateTo(AppPaths.addPayment);
                    },
                    child: Text('addPayment'.tr()),
                  ),
                ),
                ProtectedWidget(
                  permissionKey: AppPermissions.actionProductCreate,
                  child: ElevatedButton(
                    onPressed: () => navigateTo(AppPaths.productForm),
                    child: Text('addProduct'.tr()),
                  ),
                ),
                ProtectedWidget(
                  permissionKey: AppPermissions.actionOrderCreate,
                  child: ElevatedButton(
                    onPressed: () => navigateTo(AppPaths.sales),
                    child: Text('addSale'.tr()),
                  ),
                ),
                if (store?.enableVendors ?? false)
                  ProtectedWidget(
                    permissionKey: AppPermissions.actionPurchaseCreate,
                    child: ElevatedButton(
                      onPressed: () => navigateTo(AppPaths.purchase),
                      child: Text('addPurchase'.tr()),
                    ),
                  ),
                if (store?.enableReservation ?? false)
                  ProtectedWidget(
                    permissionKey:
                        AppPermissions.actionProductReservationCreate,
                    child: ElevatedButton(
                      onPressed: () =>
                          navigateTo('${AppPaths.reservations}/add'),
                      child: Text('addReservation'.tr()),
                    ),
                  ),
                if (store?.enableProductTransformation ?? false)
                  ProtectedWidget(
                    permissionKey:
                        AppPermissions.actionProductTransformationCreate,
                    child: ElevatedButton(
                      onPressed: () =>
                          navigateTo('${AppPaths.transformations}/add'),
                      child: Text('addTransformation'.tr()),
                    ),
                  ),
              ],
            ),
            Expanded(child: DesktopProductWidget()),
          ],
        ),
      ),
    );
  }
}
