import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/purchase/common/without_products_message.dart';

class PurchaseProductList extends StatelessWidget {
  final PurchaseProvider provider;
  final TextEditingController productSearchController;

  const PurchaseProductList({
    super.key,
    required this.provider,
    required this.productSearchController,
  });

  @override
  Widget build(BuildContext context) {
    if (!provider.hasProducts) {
      return const WithoutProductsMessage();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'purchaseAddProducts'.tr(),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: Sizes.height_8),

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

        // Selected products list
        if (provider.selectedProducts.isNotEmpty)
          _buildSelectedProductsList(context)
        else
          _buildEmptyProductsList(context),
      ],
    );
  }

  Widget _buildSelectedProductsList(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: provider.selectedProducts.length,
      separatorBuilder: (_, __) => Divider(height: Sizes.height_10),
      itemBuilder: (context, index) {
        final product = provider.selectedProducts.keys.elementAt(index);
        final quantity = provider.selectedProducts[product]!;
        final price = provider.customPrices[product] ?? product.price;
        final quantityController =
            TextEditingController(text: quantity.toString());
        final priceController = TextEditingController(text: price.toString());

        return ListTile(
          title: Text(
            product.productName,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          subtitle: Row(
            children: <Widget>[
              Expanded(
                child: CustomizedInputField(
                  controller: quantityController,
                  labelText: 'quantity'.tr(),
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
              SizedBox(width: Sizes.width_8),
              Expanded(
                child: CustomizedInputField(
                  controller: priceController,
                  labelText: 'price'.tr(),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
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
            ],
          ),
          trailing: IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => provider.removeProduct(product),
          ),
        );
      },
    );
  }

  Widget _buildEmptyProductsList(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
      child: Center(
        child: Text(
          'purchaseNoProductsAdded'.tr(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
      ),
    );
  }
}
