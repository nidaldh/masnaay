import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/controllers/sales_controller.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/controllers/customer_controller.dart';
import 'package:stocktaking/models/product_model.dart';
import 'package:stocktaking/models/customer_model.dart';

class RetailShopSalesScreen extends StatefulWidget {
  const RetailShopSalesScreen({super.key});

  @override
  _RetailShopSalesScreenState createState() => _RetailShopSalesScreenState();
}

class _RetailShopSalesScreenState extends State<RetailShopSalesScreen> {
  final productController = Get.find<ProductController>();
  final customerController = Get.find<CustomerController>();
  final TextEditingController searchController = TextEditingController();
  final TextEditingController paidAmountController = TextEditingController();
  CustomerModel? selectedCustomer;
  bool isFullyPaid = true;
  String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: SizedBox(
          height: Get.height - 150, //make this dynamic
          child: Column(
            children: [
              _buildAutocompleteField(),
              const SizedBox(height: 10),
              Expanded(
                child: GetBuilder<SalesController>(
                    id: 'invoiceTable',
                    builder: (salesController) {
                      if (salesController.selectedProducts.isEmpty) {
                        return const Center(
                          child: Text('لا توجد منتجات مضافة.'),
                        );
                      }
                      return Column(
                        children: [
                          Expanded(child: _buildInvoiceTable()),
                        ],
                      );
                    }),
              ),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAutocompleteField() {
    return Autocomplete<ProductModel>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<ProductModel>.empty();
        }
        return productController.products.where((ProductModel product) {
          if (product.quantity == 0) return false;
          return product.name
              .toLowerCase()
              .contains(textEditingValue.text.toLowerCase());
        });
      },
      displayStringForOption: (ProductModel option) =>
      "${option.name} -  ${option.location}",
      onSelected: (ProductModel selectedProduct) {
        Get.find<SalesController>().addProduct(selectedProduct);
      },
      fieldViewBuilder: (BuildContext context,
          TextEditingController fieldTextEditingController,
          FocusNode fieldFocusNode,
          VoidCallback onFieldSubmitted) {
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

  Widget _buildInvoiceTable() {
    return GetBuilder<SalesController>(
        id: 'invoiceTable',
        builder: (salesController) {
          return ListView.builder(
            itemCount: salesController.selectedProducts.length,
            itemBuilder: (context, index) {
              final product =
              salesController.selectedProducts.keys.elementAt(index);
              final quantity = salesController.selectedProducts[product]!;
              return _buildInvoiceRow(
                product,
                quantity,
                index,
              ); // Pass the index
            },
          );
        });
  }

  Widget _buildInvoiceRow(ProductModel product, int quantity, int index) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          color: index % 2 == 0 ? Colors.blueGrey[50] : Colors.white,
          // Background color based on even/odd
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: Colors.blueGrey, width: 1), // Border color and width
        ),
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                product.name,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
            ),
            Expanded(
              flex: 2,
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'الكمية',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                        color: Colors.blueGrey,
                        width: 1), // Border around the field
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final intQuantity = int.tryParse(value) ?? quantity;
                  Get.find<SalesController>()
                      .setProductQuantity(product, intQuantity);
                },
                controller: TextEditingController(text: quantity.toString()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'السعر ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                        color: Colors.blueGrey,
                        width: 1), // Border around the field
                  ),
                ),
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) {
                  final price = double.tryParse(value) ?? product.salePrice;
                  Get.find<SalesController>().setCustomPrice(product, price);
                },
                controller: TextEditingController(
                  text: (Get.find<SalesController>().customPrices[product] ??
                      product.salePrice)
                      .toStringAsFixed(1),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle, color: Colors.red),
              onPressed: () {
                Get.find<SalesController>().removeProduct(product);
              },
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
              bool confirmed = await _showConfirmationDialog();
              if (confirmed) {
                salesController.confirmSale();
              }
            },
            style: ElevatedButton.styleFrom(
              padding:
              const EdgeInsets.symmetric(vertical: 16.0, horizontal: 32.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: salesController.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('تأكيد البيع', style: TextStyle(fontSize: 18)),
          );
        });
  }

  Future<bool> _showConfirmationDialog() async {
    final salesController = Get.find<SalesController>();
    final customerController = Get.find<CustomerController>();
    bool isFullyPaid = true;
    String? errorMessage;
    salesController.paidAmount = salesController.getTotalPrice();
    return await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final totalAmount = salesController.getTotalPrice();
          final remainingAmount =
              totalAmount - (salesController.paidAmount ?? 0);

          void updatePaidAmount(String value) {
            final paidAmount = num.tryParse(value) ?? 0;
            if (paidAmount > totalAmount) {
              errorMessage =
              'المبلغ المدفوع يجب أن يكون أقل من أو يساوي المجموع.';
            } else {
              errorMessage = null;
              salesController.setPaidAmount(paidAmount);
            }
            setState(() {});
          }

          return AlertDialog(
            title: const Text(
              'تأكيد البيع',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Autocomplete<CustomerModel>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<CustomerModel>.empty();
                      }
                      return customerController.customers
                          .where((CustomerModel customer) {
                        return customer.name
                            .toLowerCase()
                            .contains(textEditingValue.text.toLowerCase());
                      });
                    },
                    displayStringForOption: (CustomerModel option) =>
                    option.name,
                    onSelected: (CustomerModel selectedCustomer) {
                      salesController.setSelectedCustomer(selectedCustomer);
                      setState(() {});
                    },
                    fieldViewBuilder: (
                        BuildContext context,
                        TextEditingController fieldTextEditingController,
                        FocusNode fieldFocusNode,
                        VoidCallback onFieldSubmitted,
                        ) {
                      return TextField(
                        controller: fieldTextEditingController,
                        focusNode: fieldFocusNode,
                        decoration: InputDecoration(
                          labelText: 'اختر الزبون',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.person_search),
                        ),
                      );
                    },
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'الطلب مدفوع بالكامل',
                      style: TextStyle(fontSize: 14),
                    ),
                    value: isFullyPaid,
                    onChanged: (bool? value) {
                      setState(() {
                        isFullyPaid = value ?? false;
                        if (isFullyPaid) {
                          salesController.setPaidAmount(totalAmount);
                          salesController.setSelectedCustomer(null);
                        } else {
                          salesController.setPaidAmount(0);
                        }
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  if (!isFullyPaid) ...[
                    TextField(
                      controller: paidAmountController,
                      decoration: InputDecoration(
                        labelText: 'المبلغ المدفوع',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        errorText: errorMessage,
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      onChanged: (value) => updatePaidAmount(value),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'المبلغ المتبقي: ${remainingAmount.toStringAsFixed(1)} شيكل',
                      style: TextStyle(
                        color:
                        remainingAmount < 0 ? Colors.red : Colors.black,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (salesController.selectedCustomer == null)
                      const Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: Text(
                          'يرجى اختيار زبون للطلب غير المدفوع بالكامل.',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  'إلغاء',
                  style: TextStyle(color: Colors.red),
                ),
              ),
              ElevatedButton(
                onPressed: (errorMessage != null ||
                    (!isFullyPaid &&
                        salesController.selectedCustomer == null))
                    ? null
                    : () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('تأكيد'),
              ),
            ],
          );
        },
      ),
    ) ??
        false;
  }
}