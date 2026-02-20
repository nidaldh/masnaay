import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/screens/retail_shop/mobile_product_widget.dart';
import 'package:mahaly/screens/retail_shop/desktop_product_widget.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/app_navigation_drawer.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/widgets/common/protected_widget.dart';
import 'package:mahaly/const/app_permissions.dart';

class ProductHomeScreen extends StatefulWidget {
  const ProductHomeScreen({super.key});

  @override
  State<ProductHomeScreen> createState() => _ProductHomeScreenState();
}

class _ProductHomeScreenState extends State<ProductHomeScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final storeName = UserManager.store?.storeName ?? '';

    return BaseScreen(
      title: storeName,
      paddingTop: true,
      body: ResponsiveUtils.isLargeScreen(context)
          ? DesktopProductWidget()
          : MobileProductWidget(),
      actions: [],
      drawer: const AppNavigationDrawer(),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () => navigateTo('/product-form'),
          heroTag: null,
          child: const Icon(Icons.add),
        ),
        SizedBox(height: Sizes.height_10),
        ProtectedWidget(
          permissionKey: AppPermissions.actionOrderCreate,
          child: FloatingActionButton(
            onPressed: () => navigateTo('/sales'),
            backgroundColor: Colors.orange,
            heroTag: null,
            child: const Icon(Icons.shopping_cart),
          ),
        ),
      ],
    );
  }
}
