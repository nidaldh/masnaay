import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/product/tires_and_repairs_product_model.dart';
import 'package:mahaly/screens/product_form_screen.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class TiresAndRepairsProductList extends StatelessWidget {
  const TiresAndRepairsProductList({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();

    return Obx(() {
      if (productController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return ListView.builder(
        itemCount: productController.filteredProducts.length,
        itemBuilder: (context, index) {
          final product = productController.filteredProducts[index]
              as TiresAndRepairsProductModel;
          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              tileColor: Colors.grey[200],
              leading: GestureDetector(
                onDoubleTap: () => _showAddQuantityDialog(
                  context,
                  productController,
                  product,
                ),
                child: CircleAvatar(
                  backgroundColor: product.quantity > 1
                      ? Colors.green
                      : product.quantity == 1
                          ? Colors.orange
                          : Colors.red,
                  radius: 20,
                  child: Text(
                    product.quantity.toString(),
                    style: const TextStyle(fontSize: 20, color: Colors.white),
                  ),
                ),
              ),
              title: Padding(
                padding: const EdgeInsets.only(bottom: 1.0),
                child: Text(
                  '${product.name.trim()} (${product.brandName})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                  ),
                ),
              ),
              subtitle: RichText(
                text: TextSpan(
                  style: const TextStyle(color: Colors.black87),
                  children: [
                    TextSpan(text: 'سعر البيع: ${product.salePrice}\n'),
                    TextSpan(
                      text: product.status.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: product.status.color,
                      ),
                    ),
                  ],
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit, color: Colors.blueAccent),
                onPressed: () =>
                router.push('/product/${product.id}'),
              ),
            ),
          );
        },
      );
    });
  }

  void _showAddQuantityDialog(BuildContext context,
      ProductController controller, TiresAndRepairsProductModel product) {
    final quantityController = TextEditingController();
    final costController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('إضافة كمية وتكلفة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomizedInputField(
                controller: quantityController,
                labelText: 'الكمية',
                isNumber: true,
              ),
              const SizedBox(height: 20),
              CustomizedInputField(
                controller: costController..text = product.costPrice.toString(),
                labelText: 'التكلفة',
                isNumber: true,
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('إضافة'),
              onPressed: () {
                final quantity = int.tryParse(quantityController.text) ?? 0;
                final cost = double.tryParse(costController.text) ?? 0.0;
                controller.updateProductQuantityAndCost(
                  product,
                  quantity,
                  cost,
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
