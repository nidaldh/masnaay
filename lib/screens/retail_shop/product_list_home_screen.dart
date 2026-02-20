import 'package:flutter/material.dart';
import 'package:mahaly/screens/retail_shop/mobile_product_list.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/navigation/app_navigation_drawer.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/widgets/common/protected_widget.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/widgets/product_filter_search_form.dart';

class MobileProductListScreen extends StatefulWidget {
  const MobileProductListScreen({super.key});

  @override
  State<MobileProductListScreen> createState() =>
      _MobileProductListScreenState();
}

class _MobileProductListScreenState extends State<MobileProductListScreen> {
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
      body: Column(
        children: [
          ProductFilterSearchForm(),
          Expanded(
            child: const MobileProductList(),
          ),
        ],
      ),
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
