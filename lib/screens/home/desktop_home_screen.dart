import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/retail_shop/desktop_product_widget.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/app_navigation_drawer.dart';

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
                ElevatedButton(
                    onPressed: () {
                      navigateTo('/add-contact-payment');
                    },
                    child: Text('addPayment'.tr())),
                ElevatedButton(
                  onPressed: () => navigateTo('/product-form'),
                  child: Text('addProduct'.tr()),
                ),
                ElevatedButton(
                  onPressed: () => navigateTo('/sales'),
                  child: Text('addSale'.tr()),
                ),
                if (store?.enableVendors ?? false)
                  ElevatedButton(
                    onPressed: () => navigateTo('/purchase'),
                    child: Text('addPurchase'.tr()),
                  ),
                if (store?.enableReservation ?? false)
                  ElevatedButton(
                    onPressed: () => navigateTo('/reservations/add'),
                    child: Text('addReservation'.tr()),
                  ),
                if (store?.enableProductTransformation ?? false)
                  ElevatedButton(
                    onPressed: () => navigateTo('/transformations/add'),
                    child: Text('addTransformation'.tr()),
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
