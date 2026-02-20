import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/const/store_type.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/models/product_model.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';
import 'package:stocktaking/models/retail_shop_product_model.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/screens/base_screen.dart';
import 'package:stocktaking/screens/tires_and_repairs_shop/tires_and_repairs_product_form.dart';
import 'package:stocktaking/screens/retail_shop/retail_shop_product_form.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;

  const ProductFormScreen({super.key, this.product});

  @override
  _ProductFormScreenState createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return BaseScreen(
      title: widget.product != null ? "تعديل المنتج" : "إضافة منتج جديد",
      body: _buildForm(authController),
      actions: [
        if (widget.product != null)
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text('حذف المنتج'),
                    content: const Text('هل تريد حقًا حذف هذا المنتج؟'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('إلغاء'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Get.find<ProductController>()
                              .deleteProduct(widget.product!.id);
                          //add delete function
                        },
                        child: const Text('حذف'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
      ],
    );
  }

  Widget _buildForm(AuthController authController) {
    if (authController.storeType == StoreType.tiresAndRepairs) {
      return TiresAndRepairsProductForm(
        product: widget.product as TiresAndRepairsProductModel?,
      );
    } else if (authController.storeType == StoreType.retailShop) {
      return RetailShopProductForm(
        product: widget.product as RetailShopProductModel?,
      );
    } else {
      return const Center(child: Text('نوع المتجر غير معروف'));
    }
  }
}
