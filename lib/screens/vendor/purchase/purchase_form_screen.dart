import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:mahaly/widgets/sales/purchase_products_table.dart';
import 'package:provider/provider.dart';

class PurchaseFormScreen extends StatefulWidget {
  final PurchaseModel? purchase;
  final dynamic vendorId;

  const PurchaseFormScreen({super.key, this.purchase, required this.vendorId});

  @override
  _PurchaseFormScreenState createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  final TextEditingController totalController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  DateTime selectedDate = DateTime.now();
  final _formKey = GlobalKey<FormState>();
  Map<String, String> errorMessages = {};
  bool isLoading = false;
  final TextEditingController searchController = TextEditingController();
  final purchaseProvider = PurchaseProvider();

  @override
  void initState() {
    super.initState();
    if (widget.purchase != null) {
      totalController.text = widget.purchase!.total.toString();
      notesController.text = widget.purchase?.notes ?? '';
      selectedDate = DateTime.parse(widget.purchase!.date);
      if (widget.purchase!.products.isNotEmpty) {
        for (var product in widget.purchase!.products) {
          purchaseProvider.addProduct(product);
          purchaseProvider.customPrices[product] = product.price;
          purchaseProvider.selectedProducts[product] = product.quantity;
        }
        purchaseProvider.toggleHasProducts(true);
      } else {
        purchaseProvider.toggleHasProducts(false);
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showAppDatePicker(
      context,
      initDate: selectedDate,
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  _changeIsLoding() {
    setState(() {
      isLoading = !isLoading;
    });
  }

  Future<void> _submitForm() async {
    _changeIsLoding();
    if (_formKey.currentState!.validate()) {
      final success = await purchaseProvider.submitPurchase(
        widget.vendorId,
        notesController.text,
        dateFormatter.format(selectedDate),
        num.tryParse(totalController.text) ?? 0,
        purchaseId: widget.purchase?.id,
      );
      if (success == true) {
        router.pop(true);
      }
    }
    _changeIsLoding();
  }

  Widget _buildDateSelector() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.calendar_today),
        title: Text(dateFormatter.format(selectedDate)),
        onTap: widget.purchase == null ? () => _selectDate(context) : null,
      ),
    );
  }

  Widget _buildTotalSection(PurchaseProvider provider) {
    if (!provider.hasProducts) {
      return CustomizedInputField(
        controller: totalController,
        labelText: 'المجموع',
        icon: Icons.attach_money,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'يرجى إدخال المجموع';
          }
          if (num.tryParse(value) == null || num.parse(value) <= 0) {
            return 'يرجى إدخال قيمة صحيحة';
          }
          return null;
        },
      );
    }

    return provider.selectedProducts.isEmpty
        ? const SizedBox.shrink()
        : Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'المجموع:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${provider.getTotal()} ₪',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: purchaseProvider,
      child: BaseScreen(
        paddingTop: false,
        title:
            widget.purchase == null ? 'إضافة عملية شراء' : 'تعديل عملية شراء',
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: isLoading ? null : _submitForm,
          ),
        ],
        body: Consumer<PurchaseProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  spacing: Sizes.height_5,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.purchase == null)
                      SwitchListTile(
                        title: const Text('تضمين المنتجات'),
                        subtitle: Text(
                          provider.hasProducts
                              ? 'حساب المجموع من المنتجات'
                              : 'إدخال المجموع يدوياً',
                        ),
                        value: provider.hasProducts,
                        onChanged: widget.purchase?.products.isNotEmpty ?? false
                            ? null
                            : provider.toggleHasProducts,
                        inactiveTrackColor: Colors.grey[300],
                      ),
                    if (provider.hasProducts && widget.purchase == null) ...[
                      Consumer<ProductProvider>(
                        builder: (context, productProvider, _) =>
                            ProductAutocompleteField<ProductModel>(
                          searchController: searchController,
                          onSelected: (product) => provider.addProduct(
                            PurchaseProductModel(
                              productName: product.name,
                              price: product.salePrice,
                              quantity: 1,
                              productId: product.id,
                            ),
                          ),
                          displayStringForOption: (product) => product.name,
                          filterOption: (product, text) => product.name
                              .toLowerCase()
                              .contains(text.toLowerCase()),
                        ),
                      ),
                    ],
                    _buildDateSelector(),
                    CustomizedInputField(
                      controller: notesController,
                      labelText: 'ملاحظات',
                      icon: Icons.note,
                      maxLines: 3,
                      validator: (value) {
                        if (provider.hasProducts) {
                          return null;
                        }
                        return value?.isEmpty ?? true
                            ? 'يرجى إدخال ملاحظات'
                            : null;
                      },
                    ),
                    if (provider.hasProducts) ...[
                      PurchaseProductsTable<PurchaseProductModel>(),
                      _buildDiscountSection(provider),
                    ] else
                      _buildTotalSection(provider),
                  ],
                ),
              ),
            );
          },
        ),
        floatingActionButtons: [
          if (purchaseProvider.hasProducts && widget.purchase == null)
            FloatingActionButton(
              onPressed: isLoading ? null : _showAddProductDialog,
              tooltip: 'إضافة منتج جديد',
              child: const Icon(Icons.add),
            ),
        ],
      ),
    );
  }

  Future<void> _showAddProductDialog() async {
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة منتج جديد'),
        content: Form(
          key: formKey,
          child: CustomizedInputField(
            controller: nameController,
            labelText: 'اسم المنتج',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال اسم المنتج';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final newProduct = PurchaseProductModel(
                  productName: nameController.text,
                  price: 0,
                  quantity: 0,
                  productId: '',
                );
                purchaseProvider.addProduct(newProduct);
                Navigator.pop(context);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountSection(PurchaseProvider provider) {
    if (!provider.hasProducts || provider.selectedProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomizedInputField(
              labelText: 'الخصم',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              value: provider.discount.toString(),
              onChanged: (value) {
                provider.setDiscount(num.tryParse(value) ?? 0);
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('المجموع قبل الخصم:'),
                Text('${provider.getTotal()} ₪'),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'المجموع النهائي:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${provider.getFinalTotal()} ₪',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
