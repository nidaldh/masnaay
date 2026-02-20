import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:get/get.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/product/retail_shop_product_model.dart';
import 'package:mahaly/widgets/sales/footer.dart';
import 'package:mahaly/widgets/sales/invoice_table.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';

class RetailShopSalesWidget extends StatefulWidget {
  const RetailShopSalesWidget({super.key});

  @override
  _RetailShopSalesWidgetState createState() => _RetailShopSalesWidgetState();
}

class _RetailShopSalesWidgetState extends State<RetailShopSalesWidget> {
  final productController = Get.find<ProductController>();
  final TextEditingController searchController = TextEditingController();
  List<RetailShopProductModel> products = [];

  @override
  void initState() {
    products =
        productController.products.whereType<RetailShopProductModel>().toList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<SalesProvider>(
              builder: (context, salesProvider, _) {
                return ProductAutocompleteField<RetailShopProductModel>(
                  products: products,
                  searchController: searchController,
                  onSelected: (selectedProduct) {
                    salesProvider.addProduct(selectedProduct);
                    setState(() {
                      products.remove(selectedProduct);
                      products.insert(
                          0, selectedProduct as RetailShopProductModel);
                    });
                    FocusScope.of(context).unfocus();
                  },
                  displayStringForOption: (option) =>
                      "${option.name} / ${option.location}",
                  filterOption: (product, text) {
                    if (product.quantity == 0) return false;
                    return product.name
                        .toLowerCase()
                        .contains(text.toLowerCase());
                  },
                );
              },
            ),
            SizedBox(
              child: Consumer<SalesProvider>(
                builder: (context, salesProvider, child) {
                  if (salesProvider.selectedProducts.isEmpty) {
                    return const Center(
                      child: Text('لا توجد منتجات مضافة.'),
                    );
                  }
                  return InvoiceTable<RetailShopProductModel>(
                    products: products,
                  );
                },
              ),
            ),
            Footer(),
          ],
        ),
      ),
    );
  }
}
