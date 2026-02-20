import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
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
  final invoiceAttributes = UserManager.store?.invoiceAttributes ?? [];
  final MobileScannerController cameraController = MobileScannerController();

  @override
  void initState() {
    context.read<ProductProvider>().products;
    if (context.read<ProductProvider>().products.isEmpty) {
      context.read<ProductProvider>().fetchProducts();
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: "شاشة البيع",
      paddingTop: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.discount_outlined, color: Colors.white),
          onPressed: () {
            context.read<SalesProvider>().toggleDiscountField();
          },
        ),
      ],
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<SalesProvider>(
              builder: (context, salesProvider, _) {
                return Row(
                  children: [
                    BarcodeScannerIconButton(onBarcodeDetected: (barcode) {
                      try {
                        final product =
                            context.read<ProductProvider>().products.firstWhere(
                                  (product) =>
                                      product.barcodes!.contains(barcode),
                                );
                        salesProvider.addProduct(product);
                      } catch (e) {
                        print(e.toString());
                      }
                    }),
                    Expanded(
                      child: ProductAutocompleteField<ProductModel>(
                        products: context.read<ProductProvider>().products,
                        searchController: searchController,
                        onSelected: (selectedProduct) {
                          salesProvider.addProduct(selectedProduct);
                          FocusScope.of(context).unfocus();
                        },
                        displayStringForOption: (option) =>
                            "${option.name}${invoiceAttributes.map((attribute) {
                          if (option.attributes[attribute.key] == null)
                            return '';
                          final value = option.attributes[attribute.key];
                          return " /$value";
                        }).join('  ')}",
                        filterOption: (product, text) {
                          if (product.quantity == 0) return false;
                          return product.name
                              .toLowerCase()
                              .contains(text.toLowerCase());
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
            Consumer<SalesProvider>(
              builder: (context, salesProvider, _) {
                if (salesProvider.errorMessages != null) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              salesProvider.errorMessages!,
                              style: TextStyle(color: Colors.red.shade800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return SizedBox();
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
                      InvoiceTable<ProductModel>(
                          // products: products
                          ),
                      Footer(salesProvider: salesProvider),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
