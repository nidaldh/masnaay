import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/controllers/sales_controller.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/models/product/tires_and_repairs_product_model.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/widgets/sales/confirmation_dialog.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class TiresAndRepairsSalesWidget extends StatefulWidget {
  const TiresAndRepairsSalesWidget({super.key});

  @override
  _TiresAndRepairsSalesWidgetState createState() =>
      _TiresAndRepairsSalesWidgetState();
}

class _TiresAndRepairsSalesWidgetState
    extends State<TiresAndRepairsSalesWidget> {
  final productController = Get.find<ProductController>();
  final TextEditingController searchController = TextEditingController();
  final TextEditingController paidAmountController = TextEditingController();
  List<TiresAndRepairsProductModel> products = [];

  @override
  void initState() {
    products = productController.products
        .whereType<TiresAndRepairsProductModel>()
        .toList();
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
            _buildProductAutocompleteField(),
            const SizedBox(height: 16),
            SizedBox(
              height: Get.height * 0.60,
              child: GetBuilder<SalesController>(
                id: 'invoiceTable',
                builder: (salesController) {
                  if (salesController.selectedProducts.isEmpty) {
                    return const Center(
                      child: Text('لا توجد منتجات مضافة.'),
                    );
                  }
                  return _buildInvoiceTable();
                },
              ),
            ),
            const SizedBox(height: 16),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductAutocompleteField() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.primary),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(8.0),
      child: Autocomplete<TiresAndRepairsProductModel>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (textEditingValue.text.isEmpty) {
            return const Iterable<TiresAndRepairsProductModel>.empty();
          }
          return products.where((TiresAndRepairsProductModel product) {
            if (product.quantity == 0) return false;
            return product.name
                .toLowerCase()
                .contains(textEditingValue.text.toLowerCase());
          });
        },
        displayStringForOption: (TiresAndRepairsProductModel option) =>
            "${option.name} /  ${option.brandName} / ${option.status.name}",
        onSelected: (TiresAndRepairsProductModel selectedProduct) {
          Get.find<SalesController>().addProduct(selectedProduct);
          setState(() {
            products.remove(selectedProduct);
            products.insert(0, selectedProduct);
          });
          FocusScope.of(context).unfocus();
        },
        fieldViewBuilder: (
          BuildContext context,
          TextEditingController fieldTextEditingController,
          FocusNode fieldFocusNode,
          VoidCallback onFieldSubmitted,
        ) {
          searchController.text = fieldTextEditingController.text;
          return TextField(
            controller: fieldTextEditingController,
            focusNode: fieldFocusNode,
            decoration: InputDecoration(
              labelText: 'بحث عن المنتج',
              border: InputBorder.none,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  fieldTextEditingController.clear();
                  searchController.clear();
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInvoiceTable() {
    return GetBuilder<SalesController>(
        id: 'invoiceTable',
        builder: (salesController) {
          return ListView.builder(
            itemCount: salesController.selectedProducts.length,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final product =
                  salesController.selectedProducts.keys.elementAt(index);
              final quantity = salesController.selectedProducts[product]!;
              return _buildInvoiceRow(
                product as TiresAndRepairsProductModel,
                quantity,
                salesController,
              );
            },
          );
        });
  }

  Widget _buildInvoiceRow(TiresAndRepairsProductModel product, int quantity,
      SalesController salesController) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${product.name} / ${product.brandName} / ${product.status.name}',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CustomizedInputField(
                    controller:
                        TextEditingController(text: quantity.toString()),
                    labelText: 'الكمية',
                    isNumber: true,
                    onChanged: (value) {
                      final intQuantity = int.tryParse(value) ?? 0;
                      salesController.setProductQuantity(product, intQuantity);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: CustomizedInputField(
                    controller: TextEditingController(
                        text:
                            salesController.customPrices[product]?.toString() ??
                                product.salePrice.toString()),
                    labelText: 'السعر',
                    isNumber: true,
                    onChanged: (value) {
                      final price = num.tryParse(value) ?? product.salePrice;
                      salesController.setCustomPrice(product, price);
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle, color: Colors.red),
                  onPressed: () {
                    salesController.removeProduct(product);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (salesController.validationMessages.containsKey(product))
              Text(
                salesController.validationMessages[product]!,
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return GetBuilder<SalesController>(
      id: 'totalPrice',
      builder: (salesController) {
        final totalPrice = salesController.getTotalPrice();
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.shadow.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              if (salesController.showDiscountField)
                CustomizedInputField(
                  labelText: 'الخصم الإجمالي',
                  isNumber: true,
                  onChanged: (value) {
                    final discount = double.tryParse(value) ?? 0;
                    salesController.setTotalDiscount(discount);
                  },
                ),
              SizedBox(height: salesController.showDiscountField ? 16 : 0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildConfirmButton(),
                  Text(
                    'المجموع: ${totalPrice.toStringAsFixed(1)} ₪ ',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConfirmButton() {
    return GetBuilder<SalesController>(
      id: 'totalPrice',
      assignId: true,
      builder: (salesController) {
        return ElevatedButton(
          onPressed: salesController.selectedProducts.isEmpty ||
                  salesController.isLoading
              ? null
              : () async {
                  if (salesController.validateSale()) {
                    bool confirmed = await _showConfirmationDialog();
                    if (confirmed) {
                      salesController.confirmSale();
                    }
                  }
                },
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            backgroundColor: salesController.selectedProducts.isEmpty
                ? Colors.grey
                : Colors.green[400],
          ),
          child: salesController.isLoading
              ? const CircularProgressIndicator()
              : const Text(
                  'تأكيد البيع',
                  style: TextStyle(fontSize: 12, color: Colors.white),
                ),
        );
      },
    );
  }

  Future<bool> _showConfirmationDialog() async {
    final salesController = Get.find<SalesController>();
    final customerController = Get.find<CustomerController>();
    return await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        salesController: salesController,
        customerController: customerController,
      ),
    ) ??
        false;
  }
}
