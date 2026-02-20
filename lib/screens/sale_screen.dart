import 'package:flutter/material.dart';
import 'package:mahaly/models/product/new_product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/sales/footer.dart';
import 'package:mahaly/widgets/sales/invoice_table.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';

class SaleScreen extends StatefulWidget {
  const SaleScreen({super.key});

  @override
  _SaleScreenState createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  final TextEditingController searchController = TextEditingController();
  List<NewProductModel> products = [];
  final invoiceAttributes = UserManager.store?.invoiceAttributes ?? [];

  @override
  void initState() {
    products = context.read<ProductProvider>().products;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: "شاشة البيع",
      actions: [
        IconButton(
          icon: const Icon(Icons.discount_outlined, color: Colors.white),
          onPressed: () {
            context.read<SalesProvider>().toggleDiscountField();
          },
        ),
      ],
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Consumer<SalesProvider>(
                builder: (context, salesProvider, _) {
                  return ProductAutocompleteField<NewProductModel>(
                    products: products,
                    searchController: searchController,
                    onSelected: (selectedProduct) {
                      salesProvider.addProduct(selectedProduct);
                      setState(() {
                        products.remove(selectedProduct);
                        products.insert(0, selectedProduct);
                      });
                      FocusScope.of(context).unfocus();
                    },
                    displayStringForOption: (option) =>
                        "${option.name}${invoiceAttributes.map((attribute) {
                      if (option.attributes[attribute.key] == null) return '';
                      final value = option.attributes[attribute.key];
                      return " /$value";
                    }).join('  ')}",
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
                    return Column(
                      children: [
                        if (salesProvider.errorMessages != null)
                          Card(
                            color: Colors.red.withValues(alpha: 0.8),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(Sizes.radius_10)),
                            margin: EdgeInsets.zero,
                            child: Padding(
                                padding: EdgeInsets.all(Sizes.paddingAll_16),
                                child: Text(
                                  salesProvider.errorMessages!,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: Sizes.textSize_14,
                                  ),
                                )),
                          ),
                        InvoiceTable<NewProductModel>(
                          products: products,
                        ),
                        Footer(
                          salesProvider: salesProvider,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
