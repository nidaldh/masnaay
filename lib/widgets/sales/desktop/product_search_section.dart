import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:provider/provider.dart';

/// Component for product search functionality
class ProductSearchSection extends StatelessWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final SalesProvider provider;

  const ProductSearchSection({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: OrderSummaryUtils.getSectionDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderSummaryUtils.buildSectionHeader(
              context, 'إضافة منتجات', Icons.add_shopping_cart),
          SizedBox(height: Sizes.height_12),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(Sizes.radius_8),
              border: Border.all(
                color: theme.colorScheme.outline.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                _buildBarcodeScanner(context),
                Expanded(
                  child: _buildProductAutocomplete(context),
                ),
              ],
            ),
          ),
          SizedBox(height: Sizes.height_12),
          _buildHelpText(context),
        ],
      ),
    );
  }

  Widget _buildBarcodeScanner(BuildContext context) {
    return BarcodeScannerIconButton(
      onBarcodeDetected: (barcode) {
        try {
          final product = Provider.of<ProductProvider>(context, listen: false)
              .products
              .firstWhere(
                (product) => product.barcodes!.contains(barcode),
              );
          provider.addProduct(product);
        } catch (e) {
          print(e.toString());
        }
      },
    );
  }

  Widget _buildProductAutocomplete(BuildContext context) {
    return ProductAutocompleteField<ProductModel>(
      searchController: searchController,
      onSelected: (selectedProduct) {
        provider.addProduct(selectedProduct);
        FocusScope.of(context).unfocus();
      },
      displayStringForOption: (option) =>
          "${option.name}${invoiceAttributes.map((attribute) {
        if (option.attributes[attribute.key] == null) {
          return '';
        }
        final value = option.attributes[attribute.key];
        return " /$value";
      }).join('  ')}",
      filterOption: (product, text) {
        if (product.quantity == 0) return false;
        return product.name.toLowerCase().contains(text.toLowerCase());
      },
    );
  }

  Widget _buildHelpText(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.info_outline,
          size: 14,
          color: theme.colorScheme.onSurface.withOpacity(0.6),
        ),
        SizedBox(width: 4),
        Expanded(
          child: Text(
            'اختر منتجًا من القائمة أو امسح الباركود لإضافته',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ),
      ],
    );
  }
}
