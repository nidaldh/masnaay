import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/models/retail_shop_product_model.dart';
import 'package:stocktaking/screens/product_form_screen.dart';

class RetailShopProductList extends StatelessWidget {
  const RetailShopProductList({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();
    return Obx(() {
      return ListView.builder(
        shrinkWrap: true,
        itemCount: productController.filteredProducts.length,
        itemBuilder: (context, index) {
          final product = productController.filteredProducts[index]
              as RetailShopProductModel;
          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              title: Text(
                product.name,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'الكمية: ${product.quantity}, سعر البيع: ${product.salePrice}, الموقع: ${product.location}, السعر الأدنى: ${product.minPrice}, الوصف: ${product.description}, الكمية لكل صندوق: ${product.quantityPerBox}',
              ),
              onTap: () => Get.to(() => ProductFormScreen(product: product)),
            ),
          );
        },
      );
    });
  }
}
