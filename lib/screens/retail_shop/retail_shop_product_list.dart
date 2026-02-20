import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/product/retail_shop_product_model.dart';
import 'package:mahaly/screens/product_form_screen.dart';

class RetailShopProductList extends StatelessWidget {
  const RetailShopProductList({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();
    return Obx(() {
      if (productController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        shrinkWrap: true,
        itemCount: productController.filteredProducts.length,
        itemBuilder: (context, index) {
          final product = productController.filteredProducts[index]
              as RetailShopProductModel;
          return GestureDetector(
            onDoubleTap: () => _showMoreInfoDialog(context, product),
            child: Card(
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                title: Text(
                  product.name,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'الكمية: ${product.quantity}, سعر البيع: ${product.salePrice}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  color: Theme.of(context).primaryColor,
                  onPressed: () =>
                      Get.to(() => ProductFormScreen(productId: product.id)),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Future<void> _showMoreInfoDialog(
      BuildContext context, RetailShopProductModel product) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDialogRow(
                    Icons.inventory, 'الكمية:', '${product.quantity}'),
                _buildDialogRow(
                    Icons.price_check, 'سعر البيع:', '${product.salePrice}'),
                _buildDialogRow(
                    Icons.location_on, 'الموقع:', '${product.location}'),
                _buildDialogRow(
                    Icons.attach_money, 'السعر الأدنى:', '${product.minPrice}'),
                _buildDialogRow(
                    Icons.attach_money, 'السعر التكلفة:', '${product.costPrice}'),
                _buildDialogRow(
                    Icons.description, 'الوصف:', product.description),
                _buildDialogRow(Icons.inbox, 'الكمية لكل صندوق:',
                    '${product.quantityPerBox}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label $value',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
