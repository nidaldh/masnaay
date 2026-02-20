import 'package:flutter/material.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/models/product/new_product_model.dart';
import 'package:mahaly/utils/sizes.dart';

class MobileProductList extends StatefulWidget {
  const MobileProductList({super.key});

  @override
  State<MobileProductList> createState() => _MobileProductListState();
}

class _MobileProductListState extends State<MobileProductList> {
  void initAttributes() async {}
  final mobileAttributes = UserManager.store?.mobileAttributes ?? [];

  @override
  void initState() {
    super.initState();
    initAttributes();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    if (productProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return productProvider.filteredProducts.isEmpty
        ? const Center(child: Text('لا توجد منتجات'))
        : ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_5),
            shrinkWrap: true,
            itemCount: productProvider.filteredProducts.length,
            itemBuilder: (context, index) {
              final product = productProvider.filteredProducts[index];
              return GestureDetector(
                onDoubleTap: () => showMoreInfoBottomSheet(context, product),
                child: Card(
                  margin: EdgeInsets.symmetric(vertical: Sizes.vertical_5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  child: ListTile(
                    leading: Text(
                      product.quantity.toString(),
                      style: TextStyle(
                        fontSize: Sizes.textSize_16,
                        color: product.quantity > 1
                            ? Colors.green
                            : product.quantity == 1
                                ? Colors.orange
                                : Colors.red,
                      ),
                    ),
                    title: Text(
                      product.name.trim(),
                      style: TextStyle(
                        fontSize: Sizes.textSize_16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildAttributeChip(
                            label: 'سعر البيع',
                            value: numberFormatter.format(product.salePrice)),
                        buildProductAttributes(product, mobileAttributes),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.edit, color: Colors.blueAccent),
                      onPressed: () =>
                          router.push('/product-form', extra: product.id),
                    ),
                  ),
                ),
              );
            },
          );
  }
}

Future<void> showMoreInfoBottomSheet(
  BuildContext context,
  NewProductModel product,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(Sizes.radius_20)),
    ),
    builder: (BuildContext context) {
      final filteredAttributes = (UserManager.store?.productAttributes ?? [])
          .where((attr) => product.attributes[attr.key] != null)
          .toList();

      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Wrap(
          children: [
            Padding(
              padding: EdgeInsets.only(top: Sizes.paddingAll_12),
              child: Center(
                child: Container(
                  width: Sizes.width_40,
                  height: Sizes.height_5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: Sizes.horizontal_16, vertical: Sizes.vertical_10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'معلومات المنتج',
                        style: TextStyle(
                          fontSize: Sizes.textSize_18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      )
                    ],
                  ),
                  Divider(),
                  SizedBox(height: Sizes.height_8),
                  _buildDialogRow(Icons.inventory, 'الاسم:', product.name),
                  if (product.isCountable)
                    _buildDialogRow(
                        Icons.inventory, 'الكمية:', '${product.quantity}'),
                  _buildDialogRow(
                      Icons.price_check, 'سعر البيع:', '${product.salePrice}'),
                  _buildDialogRow(Icons.price_check, 'سعر التكلفة:',
                      '${product.costPrice}'),
                  if (filteredAttributes.isNotEmpty) ...[
                    SizedBox(height: Sizes.height_10),
                    Text(
                      'الخصائص:',
                      style: TextStyle(
                        fontSize: Sizes.textSize_16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: Sizes.height_8),
                    Container(
                      constraints: BoxConstraints(
                        maxHeight: Sizes.height_200,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: BouncingScrollPhysics(),
                        itemCount: filteredAttributes.length,
                        separatorBuilder: (_, __) => Divider(
                          height: Sizes.height_5,
                          color: Colors.grey[300],
                        ),
                        itemBuilder: (context, index) {
                          final attr = filteredAttributes[index];
                          return _buildDialogRow(
                            Icons.inventory,
                            attr.name,
                            product.attributes[attr.key],
                          );
                        },
                      ),
                    ),
                  ],
                  SizedBox(height: Sizes.height_16),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildDialogRow(IconData icon, String label, dynamic value) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: Sizes.height_5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: Sizes.iconSize_20, color: Colors.blueGrey),
        SizedBox(width: Sizes.width_8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style:
                  TextStyle(fontSize: Sizes.textSize_14, color: Colors.black87),
              children: [
                TextSpan(
                  text: '$label ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: '$value'),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

void _showAddQuantityDialog(
    BuildContext context, ProductProvider provider, NewProductModel product) {
  final quantityController = TextEditingController();
  final costController = TextEditingController();

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('إضافة كمية وتكلفة',
            style: TextStyle(fontSize: Sizes.textSize_18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomizedInputField(
              controller: quantityController,
              labelText: 'الكمية',
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: Sizes.height_20),
            CustomizedInputField(
              controller: costController..text = product.costPrice.toString(),
              labelText: 'التكلفة',
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            child: Text('إلغاء', style: TextStyle(fontSize: Sizes.textSize_16)),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            child: Text('إضافة', style: TextStyle(fontSize: Sizes.textSize_16)),
            onPressed: () {
              final quantity = int.tryParse(quantityController.text) ?? 0;
              final cost = double.tryParse(costController.text) ?? 0.0;
              // provider.updateProductQuantityAndCost(
              //   product,
              //   quantity,
              //   cost,
              // );
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}

Widget buildProductAttributes(
    NewProductModel product, List<dynamic> mobileAttributes) {
  return Padding(
    padding: EdgeInsets.only(top: Sizes.height_3),
    child: Wrap(
      runSpacing: Sizes.height_3,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: mobileAttributes.map((attribute) {
        if (product.attributes[attribute.key] == null) {
          return SizedBox.shrink();
        }
        return buildAttributeChip(
          label: '${attribute.name}:',
          value: product.attributes[attribute.key].toString(),
        );
      }).toList(),
    ),
  );
}

Widget buildAttributeChip({required String label, required String value}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.grey.shade300),
    ),
    child: RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: Sizes.textSize_12,
          color: Colors.grey.shade800,
        ),
        children: [
          TextSpan(
            text: label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          TextSpan(
              text: " $value",
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: Sizes.textSize_14)),
        ],
      ),
    ),
  );
}
