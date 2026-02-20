import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/models/user_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/barcode_print_dialog.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductActionsDropdown extends StatelessWidget {
  final String productId;
  final String productName;
  final ProductModel? product;

  const ProductActionsDropdown({
    super.key,
    required this.productId,
    required this.productName,
    this.product,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final productProvider = context.read<ProductProvider>();
    final permissionProvider = context.read<PermissionProvider>();
    final canDelete =
        permissionProvider.hasPermission(AppPermissions.actionProductDelete);

    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: colorScheme.onPrimary),
      onSelected: (value) async {
        switch (value) {
          case 'delete':
            _showDeleteDialog(context, productProvider);
            break;
          case 'sales':
            navigateTo(
              '/product/$productId/sales-report',
              extra: productName,
            );
            break;
          case 'history':
            navigateTo('/product/$productId/history');
            break;
          case 'printBarcode':
            await _showPrintBarcodeDialog(context, productProvider);
            break;
        }
      },
      itemBuilder: (BuildContext context) {
        final items = <PopupMenuEntry<String>>[];

        if (canDelete) {
          items.add(
            PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(Icons.delete, color: Colors.red),
                  const SizedBox(width: 8),
                  Text('delete'.tr()),
                ],
              ),
            ),
          );
        }

        items.addAll([
          PopupMenuItem<String>(
            value: 'sales',
            child: Row(
              children: [
                Icon(Icons.bar_chart, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text('salesReport'.tr()),
              ],
            ),
          ),
          if (UserManager.user?.userType == UserType.admin)
            PopupMenuItem<String>(
              value: 'history',
              child: Row(
                children: [
                  Icon(Icons.history, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text('history'.tr()),
                ],
              ),
            ),
          // Print barcode option - only show if product has barcodes
          if (_hasBarcodes())
            PopupMenuItem<String>(
              value: 'printBarcode',
              child: Row(
                children: [
                  Icon(Icons.print, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text('printBarcode'.tr()),
                ],
              ),
            ),
        ]);

        return items;
      },
    );
  }

  bool _hasBarcodes() {
    if (product != null) {
      return product!.barcodes != null && product!.barcodes!.isNotEmpty;
    }
    return false;
  }

  Future<void> _showPrintBarcodeDialog(
      BuildContext context, ProductProvider productProvider) async {
    // Get the product if not provided
    ProductModel? productToPrint = product;
    if (productToPrint == null) {
      try {
        productToPrint = await productProvider.getProductById(productId);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('errorSavingProduct'.tr()),
            ),
          );
        }
        return;
      }
    }

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => BarcodePrintDialog(
          product: productToPrint!,
        ),
      );
    }
  }

  void _showDeleteDialog(
      BuildContext context, ProductProvider productProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('deleteProduct'.tr()),
          content: Text('deleteProductConfirm'.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('cancel'.tr()),
            ),
            TextButton(
              onPressed: () {
                productProvider.deleteProduct(context, productId);
                Navigator.of(context).pop();
                GoRouter.of(context).pop();
              },
              child: Text('delete'.tr()),
            ),
          ],
        );
      },
    );
  }
}
