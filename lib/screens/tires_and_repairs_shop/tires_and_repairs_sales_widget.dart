import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/controllers/sales_controller.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';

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
  List<TiresAndRepairsProductModel> products = [];

  @override
  void initState() {
    products = productController.products
        .whereType<TiresAndRepairsProductModel>()
        .where((product) => product.location == "المحل")
        .toList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0),
      child: Column(
        children: [
          _buildAutocompleteField(),
          GetBuilder<SalesController>(
            id: 'invoiceTable',
            builder: (salesController) {
              if (salesController.selectedProducts.isEmpty) {
                return SizedBox(
                  height: Get.height *
                      (salesController.showDiscountField ? 0.6 : 0.65),
                  child: const Center(
                    child: Text('لا توجد منتجات مضافة.'),
                  ),
                );
              }
              return _buildInvoiceTable();
            },
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildAutocompleteField() {
    return Autocomplete<TiresAndRepairsProductModel>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<TiresAndRepairsProductModel>.empty();
        }

        return products.where((TiresAndRepairsProductModel product) {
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
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
    );
  }

  Widget _buildInvoiceHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(
              flex: 3,
              child: Text('اسم المنتج',
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 2,
              child: Text('الكمية',
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 2,
              child: Text('السعر ',
                  style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 40), // For the remove button
        ],
      ),
    );
  }

  Widget _buildInvoiceTable() {
    return GetBuilder<SalesController>(
        id: 'invoiceTable',
        builder: (salesController) {
          return Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: salesController.selectedProducts.length,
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
            ),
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
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${product.name} / ${product.brandName} / ${product.status.name}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'الكمية',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final intQuantity = int.tryParse(value) ?? quantity;
                      salesController.setProductQuantity(product, intQuantity);
                    },
                    controller:
                        TextEditingController(text: quantity.toString()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'السعر ',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      final price = double.tryParse(value) ?? product.salePrice;
                      salesController.setCustomPrice(product, price);
                    },
                    controller: TextEditingController(
                        text: (salesController.customPrices[product] ??
                                product.salePrice)
                            .toStringAsFixed(1)),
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
            color: Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              if (salesController.showDiscountField)
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'الخصم الإجمالي',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (value) {
                    final discount = double.tryParse(value) ?? 0;
                    salesController.setTotalDiscount(discount);
                  },
                ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildConfirmButton(),
                  Text(
                    'المجموع: ${totalPrice.toStringAsFixed(1)} شيكل ',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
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
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              backgroundColor: Colors.green[400],
            ),
            child: salesController.isLoading
                ? const CircularProgressIndicator()
                : const Text(
                    'تأكيد البيع',
                    style: TextStyle(fontSize: 18),
                  ),
          );
        });
  }

  Future<bool> _showConfirmationDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('تأكيد البيع'),
            content: const Text('هل أنت متأكد من رغبتك في تأكيد البيع؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('تأكيد'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
