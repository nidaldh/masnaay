import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';
import 'package:stocktaking/screens/product_form_screen.dart';

class TiresAndRepairsProductList extends StatelessWidget {
  const TiresAndRepairsProductList({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();
    return Obx(() {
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
              leading: CircleAvatar(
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
                      text: 'الموقع: ${product.location}\n',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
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
                    Get.to(() => ProductFormScreen(product: product)),
              ),
            ),
          );
        },
      );
    });
  }
}