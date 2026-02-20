import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/purchase/common/without_products_message.dart';

class PurchaseProductTable extends StatelessWidget {
  final PurchaseProvider provider;
  final TextEditingController productSearchController;

  const PurchaseProductTable({
    super.key,
    required this.provider,
    required this.productSearchController,
  });

  @override
  Widget build(BuildContext context) {
    if (!provider.hasProducts) {
      return WithoutProductsMessage(iconSize: Sizes.iconSize_64);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'purchaseInvoiceProducts'.tr(),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: Sizes.height_16),

        // Product search field
        ProductAutocompleteField<ProductModel>(
          searchController: productSearchController,
          onSelected: (product) {
            final purchaseProduct = PurchaseProductModel(
              productId: product.id,
              productName: product.name,
              price: (product.costPrice != null && product.costPrice! > 0)
                  ? product.costPrice!
                  : product.salePrice,
              quantity: 1,
            );
            provider.addProduct(purchaseProduct);
            productSearchController.clear();
            FocusScope.of(context).unfocus();
          },
          displayStringForOption: (product) =>
              '${product.name} (${'purchaseStock'.tr()}: ${product.quantity})',
        ),
        SizedBox(height: Sizes.height_16),

        // Product table
        Expanded(
          child: provider.selectedProducts.isNotEmpty
              ? SingleChildScrollView(
                  child: _buildSelectedProductsTable(context),
                )
              : _buildEmptyProductsMessage(context),
        ),
      ],
    );
  }

  Widget _buildSelectedProductsTable(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3), // Product name
        1: FlexColumnWidth(2), // Price
        2: FlexColumnWidth(2), // Quantity
        3: FlexColumnWidth(1), // Actions
      },
      border: TableBorder.all(
        color: Colors.grey.shade300,
        width: 1,
        style: BorderStyle.solid,
      ),
      children: [
        // Header row
        TableRow(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
          ),
          children: [
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  'product'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  'price'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(
                  'quantity'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Text(''),
              ),
            ),
          ],
        ),
        // Product rows
        ...provider.selectedProducts.entries.map((entry) {
          final product = entry.key;
          final quantity = entry.value;
          final price = provider.customPrices[product] ?? product.price;
          final quantityController =
              TextEditingController(text: quantity.toString());
          final priceController = TextEditingController(text: price.toString());

          return TableRow(
            children: [
              // Product name
              TableCell(
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  child: Text(
                    product.productName,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              // Price
              TableCell(
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  child: CustomizedInputField(
                    controller: priceController,
                    labelText: '',
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      final newPrice = num.tryParse(value) ?? price;
                      if (newPrice != price) {
                        provider.setCustomPrice(product, newPrice);
                      }
                    },
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty ||
                          (num.tryParse(value) ?? -1) < 0) {
                        return 'purchaseInvalidValue'.tr();
                      }
                      return null;
                    },
                  ),
                ),
              ),
              // Quantity
              TableCell(
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  child: CustomizedInputField(
                    controller: quantityController,
                    labelText: '',
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final newQuantity = num.tryParse(value) ?? quantity;
                      if (newQuantity != quantity) {
                        provider.setProductQuantity(product, newQuantity);
                      }
                    },
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty ||
                          (num.tryParse(value) ?? 0) <= 0) {
                        return 'purchaseInvalidValue'.tr();
                      }
                      return null;
                    },
                  ),
                ),
              ),
              // Delete action
              TableCell(
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  child: IconButton(
                    icon: Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => provider.removeProduct(product),
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildEmptyProductsMessage(BuildContext context) {
    return Center(
      child: Text(
        'purchaseNoProductsAdded'.tr(),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
      ),
    );
  }
}
