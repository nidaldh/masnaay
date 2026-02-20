import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/controllers/sales_controller.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/controllers/customer_controller.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';
import 'package:stocktaking/models/customer_model.dart';
import 'package:stocktaking/widgets/customized_input_field.dart';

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

  // Product Autocomplete Field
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
                    keyboardType: TextInputType.number,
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
                    keyboardType: TextInputType.number,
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
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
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
                    'المجموع: ${totalPrice.toStringAsFixed(1)} شيكل ',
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
                        CustomizedInputField(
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
                          labelText: 'المبلغ المدفوع',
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
