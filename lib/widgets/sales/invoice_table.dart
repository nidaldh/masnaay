import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/sizes.dart';

class InvoiceTable<T extends ProductModel> extends StatelessWidget {
  final List<T> products;

  const InvoiceTable({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return Consumer<SalesProvider>(
      builder: (context, salesProvider, child) {
        return SingleChildScrollView(
          child: Column(
            children: salesProvider.selectedProducts.keys.map((product) {
              final quantity = salesProvider.selectedProducts[product]!;
              return _buildInvoiceRow(
                product as T,
                quantity,
                salesProvider,
                context: context,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildInvoiceRow(T product, int quantity, SalesProvider salesProvider,
      {required BuildContext context}) {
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
              product.name,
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
                    initialValue: quantity.toString(),
                    labelText: 'الكمية',
                    isNumber: true,
                    onChanged: (value) {
                      final intQuantity = int.tryParse(value) ?? 0;
                      salesProvider.setProductQuantity(product, intQuantity);
                    },
                  ),
                ),
                SizedBox(width: Sizes.width_10),
                Expanded(
                  flex: 2,
                  child: CustomizedInputField(
                    initialValue:
                        salesProvider.customPrices[product]?.toString() ??
                            product.salePrice.toString(),
                    labelText: 'السعر',
                    isNumber: true,
                    onChanged: (value) {
                      final price = num.tryParse(value) ?? product.salePrice;
                      salesProvider.setCustomPrice(product, price);
                    },
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.remove_circle,
                      color: Colors.red, size: Sizes.iconSize_20),
                  onPressed: () {
                    salesProvider.removeProduct(product);
                  },
                ),
              ],
            ),
            SizedBox(height: Sizes.height_8),
            if (salesProvider.validationMessages.containsKey(product))
              Text(
                salesProvider.validationMessages[product]!,
                style:
                    TextStyle(color: Colors.red, fontSize: Sizes.textSize_14),
              ),
          ],
        ),
      ),
    );
  }
}
