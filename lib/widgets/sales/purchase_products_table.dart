import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/sizes.dart';

class PurchaseProductsTable<T extends PurchaseProductModel>
    extends StatelessWidget {
  PurchaseProductsTable({super.key});

  final invoiceAttributes = UserManager.store?.invoiceAttributes ?? [];

  @override
  Widget build(BuildContext context) {
    return Consumer<PurchaseProvider>(
      builder: (context, purchaseProvider, child) {
        return SingleChildScrollView(
          child: Column(
            children: purchaseProvider.selectedProducts.keys.map((product) {
              final quantity = purchaseProvider.selectedProducts[product]!;
              return _buildInvoiceRow(
                product as T,
                quantity,
                purchaseProvider,
                context: context,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildInvoiceRow(
    PurchaseProductModel product,
    num quantity,
    PurchaseProvider purchaseProvider, {
    required BuildContext context,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        side: BorderSide(color: Colors.grey.shade300, width: Sizes.size_1),
      ),
      margin: EdgeInsets.symmetric(vertical: Sizes.vertical_10),
      elevation: Sizes.elevation_3,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.productName,
              style: TextStyle(
                fontSize: Sizes.textSize_16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            SizedBox(height: Sizes.height_8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CustomizedInputField(
                    value: quantity.toString(),
                    labelText: 'الكمية',
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (value) {
                      if (!value.endsWith('.') && value.isNotEmpty) {
                        purchaseProvider.setProductQuantity(
                            product, num.parse(value));
                      } else if (value.isEmpty) {
                        purchaseProvider.setProductQuantity(product, 0);
                      }
                    },
                  ),
                ),
                SizedBox(width: Sizes.width_10),
                Expanded(
                  flex: 2,
                  child: CustomizedInputField(
                    value: purchaseProvider.customPrices[product]?.toString() ??
                        product.price.toString(),
                    labelText: 'السعر',
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      if (!value.endsWith('.') && value.isNotEmpty) {
                        purchaseProvider.setCustomPrice(
                            product, num.parse(value));
                      } else if (value.isEmpty) {
                        purchaseProvider.setCustomPrice(product, 0);
                      }
                    },
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.remove_circle,
                      color: Colors.red, size: Sizes.iconSize_20),
                  onPressed: () {
                    purchaseProvider.removeProduct(product);
                  },
                ),
              ],
            ),
            SizedBox(height: Sizes.height_8),
            if (purchaseProvider.validationMessages.containsKey(product))
              Text(
                purchaseProvider.validationMessages[product]!,
                style:
                    TextStyle(color: Colors.red, fontSize: Sizes.textSize_14),
              ),
          ],
        ),
      ),
    );
  }
}
