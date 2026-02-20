import 'package:flutter/material.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/footer.dart';
import 'package:mahaly/widgets/sales/invoice_table.dart';
import 'package:provider/provider.dart';

class EditOrderScreen extends StatefulWidget {
  final OrderModel order;

  const EditOrderScreen({super.key, required this.order});

  @override
  _EditOrderScreenState createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  late SalesProvider _salesProvider;

  @override
  void initState() {
    super.initState();
    _salesProvider = SalesProvider();
    _salesProvider.discountAmountController.text =
        widget.order.totalDiscount?.toString() ?? '0';

    _initializeOrder();
  }

  void _initializeOrder() {
    widget.order.products?.forEach((orderProduct) {
      final product = context.read<ProductProvider>().products.firstWhere(
            (p) => p.id == orderProduct.productId,
            orElse: () => ProductModel(
              id: orderProduct.productId,
              name: orderProduct.name,
              salePrice: orderProduct.price,
              costPrice: orderProduct.costPrice,
              quantity: orderProduct.quantity,
            ),
          );

      _salesProvider.selectedProducts[product] = orderProduct.quantity;
      _salesProvider.customPrices[product] = orderProduct.price;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _salesProvider,
      child: BaseScreen(
        title: 'تعديل الطلب',
        actions: [
          IconButton(
            icon: const Icon(
              Icons.discount_outlined,
              color: Colors.white,
            ),
            onPressed: () {
              _salesProvider.toggleDiscountField();
            },
          ),
        ],
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Consumer<SalesProvider>(
                builder: (context, __, _) => Column(
                  children: [
                    if (_salesProvider.errorMessages != null)
                      Card(
                        color: Colors.red.withValues(alpha: 0.8),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(Sizes.radius_10)),
                        margin: EdgeInsets.zero,
                        child: Padding(
                            padding: EdgeInsets.all(Sizes.paddingAll_16),
                            child: Text(
                              _salesProvider.errorMessages!,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: Sizes.textSize_14,
                              ),
                            )),
                      ),
                    InvoiceTable<ProductModel>(
                        // products: _salesProvider.products,
                        ),
                    Footer(
                      salesProvider: _salesProvider,
                      orderId: widget.order.id,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
