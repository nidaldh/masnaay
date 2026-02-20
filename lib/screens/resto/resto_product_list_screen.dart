import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/product/resto_product_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/product_form_screen.dart';

class RestaurantProductListScreen extends StatelessWidget {
  const RestaurantProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'قائمة البضائع',
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () {
            Get.to(() => const ProductFormScreen(productId: null));
          },
          child: const Icon(Icons.add),
        ),
      ],
      body: GetBuilder<ProductController>(
        id: 'products',
        builder: (productController) {
          if (productController.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 20),
                  const Text(
                    'لا توجد منتجات',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: productController.products.length,
            itemBuilder: (context, index) {
              final product =
              productController.products[index] as RestaurantProductModel;
              return Card(
                margin: const EdgeInsets.only(bottom: 16.0),
                elevation: 3.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  title: Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    product.countable
                        ? 'الكمية: ${product.quantity}, سعر التكلفة: ${product.costPrice}'
                        : 'غير قابل للعد',
                    style: TextStyle(
                      fontSize: 14,
                      color: product.countable ? Colors.black87 : Colors.grey,
                    ),
                  ),
                  trailing: Icon(Icons.edit, color: Theme.of(context).primaryColor),
                  onTap: () {
                    Get.to(() => ProductFormScreen(productId: product.id));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}