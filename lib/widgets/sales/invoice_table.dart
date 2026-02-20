import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/sizes.dart';

class InvoiceTable<T extends ProductModel> extends StatelessWidget {
  InvoiceTable({super.key});

  final invoiceAttributes = UserManager.store?.invoiceAttributes ?? [];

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

  Widget _buildInvoiceRow(
    product,
    dynamic quantity,
    SalesProvider salesProvider, {
    required BuildContext context,
  }) {
    return Dismissible(
      key: Key(product.id.toString()),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.symmetric(horizontal: 20),
        color: Colors.red,
        child: Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => salesProvider.removeProduct(product),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          side: BorderSide(color: Colors.grey.shade300, width: Sizes.size_1),
        ),
        margin: EdgeInsets.symmetric(vertical: Sizes.vertical_5),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      product.name +
                          invoiceAttributes.map((attribute) {
                            if (product.attributes[attribute.key] == null) {
                              return '';
                            }
                            final value = product.attributes[attribute.key];
                            return " /$value";
                          }).join('  '),
                      style: TextStyle(
                        fontSize: Sizes.textSize_16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  Text(
                    numberFormatter.format(
                        (salesProvider.customPrices[product] ??
                                product.salePrice) *
                            quantity),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_10),
              Row(
                children: [
                  // Quantity control with +/- buttons
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomizedInputField(
                            value: quantity.toString(),
                            labelText: 'الكمية',
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              if (!value.endsWith('.') && value.isNotEmpty) {
                                salesProvider.setProductQuantity(
                                    product, num.parse(value));
                              } else if (value.isEmpty) {
                                salesProvider.setProductQuantity(product, 0);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: Sizes.width_10),
                  Expanded(
                    flex: 2,
                    child: CustomizedInputField(
                      value: salesProvider.customPrices[product]?.toString() ??
                          product.salePrice.toString(),
                      labelText: 'السعر',
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                      onChanged: (value) {
                        if (!value.endsWith('.') && value.isNotEmpty) {
                          salesProvider.setCustomPrice(
                              product, num.parse(value));
                        } else if (value.isEmpty) {
                          salesProvider.setCustomPrice(product, 0);
                        }
                      },
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.clear,
                        color: Colors.red, size: Sizes.iconSize_25),
                    onPressed: () => salesProvider.removeProduct(product),
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_5),
              if (salesProvider.validationMessages.containsKey(product))
                Container(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    salesProvider.validationMessages[product]!,
                    style: TextStyle(
                        color: Colors.red, fontSize: Sizes.textSize_14),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
