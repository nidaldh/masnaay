import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/responsive_layout.dart';
import 'package:mahaly/screens/sale/desktop_sale_layout.dart';
import 'package:mahaly/screens/sale/mobile_sale_layout.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class SaleScreen extends StatefulWidget {
  const SaleScreen({super.key});

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  final TextEditingController searchController = TextEditingController();
  final invoiceAttributes = UserManager.store?.invoiceAttributes ?? [];
  final MobileScannerController cameraController = MobileScannerController();

  @override
  void initState() {
    context.read<ProductProvider>().products;
    if (context.read<ProductProvider>().products.isEmpty) {
      context.read<ProductProvider>().fetchProducts(showLoading: false);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: "addSale".tr(),
      body: ResponsiveLayout(
        mobileBody: MobileSaleLayout(
          searchController: searchController,
          invoiceAttributes: invoiceAttributes,
          cameraController: cameraController,
        ),
        desktopBody: DesktopSaleLayout(
          searchController: searchController,
          invoiceAttributes: invoiceAttributes,
          cameraController: cameraController,
        ),
      ),
    );
  }
}
