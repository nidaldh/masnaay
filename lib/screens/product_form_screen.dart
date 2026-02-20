import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/product/car_wash_product_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/resto_product_model.dart';
import 'package:mahaly/models/product/retail_shop_product_model.dart';
import 'package:mahaly/models/product/tires_and_repairs_product_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/car_wash/car_wash_product_form.dart';
import 'package:mahaly/screens/resto/resto_product_form.dart';
import 'package:mahaly/screens/retail_shop/retail_shop_product_form.dart';
import 'package:mahaly/screens/sales/product_sales_report_screen.dart';
import 'package:mahaly/screens/tires_and_repairs_shop/tires_and_repairs_product_form.dart';
import 'package:mahaly/utils/user_manager.dart';

class ProductFormScreen extends StatefulWidget {
  final dynamic productId;

  const ProductFormScreen({super.key, required this.productId});

  @override
  _ProductFormScreenState createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final ProductController productController = Get.find<ProductController>();
  ProductModel? product;
  Map<String, String> errors = {};

  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      _fetchProductDetails(widget.productId!);
    }
  }

  Future<void> _fetchProductDetails(dynamic productId) async {
    product = await productController.getProductById(productId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: widget.productId != null ? "تعديل المنتج" : "إضافة منتج جديد",
      body: _buildForm(),
      actions: [
        if (widget.productId != null) ...[
          IconButton(
            icon: const Icon(
              Icons.delete,
              color: Colors.red,
            ),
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
                          productController.deleteProduct(widget.productId!);
                          Navigator.of(context).pop();
                          Get.back();
                        },
                        child: const Text('حذف'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          IconButton(
              onPressed: () {
                router.push('/product/${product?.id}/sales-report');
              },
              icon: const Icon(Icons.bar_chart)),
        ],
      ],
    );
  }

  Widget _buildForm() {
    if (product == null && widget.productId != null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (UserManager.store!.storeType == StoreType.tiresAndRepairs) {
      return TiresAndRepairsProductForm(
        product: product as TiresAndRepairsProductModel?,
      );
    } else if (UserManager.store!.storeType == StoreType.retailShop) {
      return RetailShopProductForm(
        product: product as RetailShopProductModel?,
      );
    } else if (UserManager.store!.storeType == StoreType.carWash) {
      return CarWashProductForm(product: product as CarWashProductModel?);
    } else if (UserManager.store!.storeType == StoreType.restaurant) {
      return RestaurantProductForm(
        product: product as RestaurantProductModel?,
      );
    }
    return const Center(child: Text('نوع المتجر غير معروف'));
  }
}
