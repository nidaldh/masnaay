import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:mahaly/widgets/sales/invoice_table.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:provider/provider.dart';

class ProductsStep extends StatelessWidget {
  final SalesProvider provider;
  final TextEditingController searchController;
  final List invoiceAttributes;

  const ProductsStep({
    super.key,
    required this.provider,
    required this.searchController,
    required this.invoiceAttributes,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Sizes.height_8,
        children: [
          _buildSearchBarCard(context),
          if (provider.errorMessages != null)
            _buildErrorBanner(context, provider.errorMessages!),
          if (provider.selectedProducts.isEmpty)
            _buildEmptyState(context)
          else
            _buildInvoiceCard(),
        ],
      ),
    );
  }

  Widget _buildSearchBarCard(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
      elevation: Sizes.elevation_2,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_12,
          vertical: Sizes.paddingAll_8,
        ),
        child: Row(
          children: [
            BarcodeScannerIconButton(onBarcodeDetected: (barcode) {
              try {
                final product =
                    context.read<ProductProvider>().products.firstWhere(
                          (product) => product.barcodes!.contains(barcode),
                        );
                provider.addProduct(product);
              } catch (_) {}
            }),
            Expanded(
              child: ProductAutocompleteField<ProductModel>(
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
                checkAvailability: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(BuildContext context, String message) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
      child: Dismissible(
        key: ValueKey(message),
        direction: DismissDirection.endToStart,
        onDismissed: (_) {},
        background: SizedBox.shrink(),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(Sizes.paddingAll_12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(Sizes.radius_8),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red),
              SizedBox(width: Sizes.width_8),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: Colors.red.shade800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Sizes.radius_12),
        ),
        child: Column(
          children: [
            Icon(Icons.shopping_cart_outlined,
                size: Sizes.iconSize_40,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            SizedBox(height: Sizes.height_8),
            Text('emptyCart'.tr()),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceCard() {
    return Card(
      elevation: Sizes.elevation_2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_8),
        child: InvoiceTable<ProductModel>(),
      ),
    );
  }
}
