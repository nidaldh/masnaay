import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/user_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/barcode_print_dialog.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductActionButtons extends StatelessWidget {
  final ProductModel product;

  const ProductActionButtons({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final isAdmin = UserManager.user?.userType == UserType.admin;
    final hasBarcodes =
        product.barcodes != null && product.barcodes!.isNotEmpty;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // if (canEdit)
          //   _buildActionButton(
          //     context,
          //     icon: Icons.edit,
          //     label: 'edit'.tr(),
          //     color: colorScheme.primary,
          //     onPressed: () => context.push('/product/${product.id}/edit'),
          //   ),
          _buildActionButton(
            context,
            icon: Icons.bar_chart,
            label: 'salesReport'.tr(),
            color: colorScheme.primary,
            onPressed: () => context.push(
              '/product/${product.id}/sales-report',
              extra: product.name,
            ),
          ),
          if (isAdmin)
            _buildActionButton(
              context,
              icon: Icons.history,
              label: 'history'.tr(),
              color: colorScheme.primary,
              onPressed: () => context.push('/product/${product.id}/history'),
            ),
          if (hasBarcodes)
            _buildActionButton(
              context,
              icon: Icons.print,
              label: 'printBarcode'.tr(),
              color: colorScheme.primary,
              onPressed: () => _showPrintBarcodeDialog(context),
            ),
          // if (canDelete)
          //   _buildActionButton(
          //     context,
          //     icon: Icons.delete,
          //     label: 'delete'.tr(),
          //     color: Colors.red,
          //     onPressed: () => _showDeleteDialog(context),
          //   ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: EdgeInsets.only(right: Sizes.p8),
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: color),
        label: Text(label, style: TextStyle(color: color)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withValues(alpha: 0.5)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Future<void> _showPrintBarcodeDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => BarcodePrintDialog(
        product: product,
      ),
    );
  }
}
