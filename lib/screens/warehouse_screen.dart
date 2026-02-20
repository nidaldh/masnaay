import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/controllers/warehouse_provider.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/warehouse_product_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key});

  @override
  _WarehouseScreenState createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen> {
  final TextEditingController searchController = TextEditingController();
  late WarehouseProvider warehouseProvider;

  @override
  void initState() {
    super.initState();
    // Ensure the provider is initialized but don't access it here
    // It will be accessed in didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Access the provider here after the widget is properly built
    warehouseProvider = Provider.of<WarehouseProvider>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'المستودع',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'بحث عن المنتج',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    warehouseProvider.filterProductsByName('');
                  },
                ),
              ),
              onChanged: (value) {
                warehouseProvider.filterProductsByName(value);
              },
            ),
          ),
          Expanded(
            child: Consumer<WarehouseProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.filteredWarehouseProducts.isEmpty) {
                  return const Center(
                      child: Text('لا توجد منتجات في المستودع.'));
                }
                return ListView.builder(
                  itemCount: provider.filteredWarehouseProducts.length,
                  itemBuilder: (context, index) {
                    final product =
                    provider.filteredWarehouseProducts.elementAt(index);
                    int quantity = product.quantity;
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(child: Text('$quantity')),
                        title: Text(
                          product.productName,
                        ),
                        subtitle: Text('سعر التكلفة: ${product.costPrice}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                _showEditProductDialog(
                                    context, provider, product);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.move_up),
                              onPressed: () {
                                _showMoveQuantityDialog(
                                    context, provider, product, quantity);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () {
            _showAddProductDialog(context, warehouseProvider);
          },
          child: const Icon(Icons.add),
        ),
      ],
    );
  }

  void _showMoveQuantityDialog(
      BuildContext context,
      WarehouseProvider provider,
      WarehouseProduct product,
      int maxQuantity,
      ) {
    final TextEditingController quantityController = TextEditingController();
    String? errorMessage;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return AlertDialog(
                title: const Text('حدد الكمية المراد نقلها'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomizedInputField(
                      controller: quantityController,
                      labelText: 'الكمية',
                      keyboardType: TextInputType.number,
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 10),
                      Flexible(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                          softWrap: true,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                    ],
                  ],
                ),
                actions: <Widget>[
                  TextButton(
                    child: const Text('إلغاء'),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    child: const Text('نقل'),
                    onPressed: () {
                      setState(() {
                        errorMessage = null;
                      });

                      int? quantity = int.tryParse(quantityController.text);

                      if (quantity == null ||
                          quantity <= 0 ||
                          quantity > maxQuantity) {
                        setState(() {
                          errorMessage =
                          'يرجى إدخال كمية صالحة. يجب أن تكون الكمية أكبر من 0 وأقل من أو تساوي $maxQuantity.';
                        });
                        return;
                      }

                      provider.moveProductToMainList(product, quantity);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              );
            });
      },
    );
  }

  void _showEditProductDialog(
      BuildContext context,
      WarehouseProvider provider,
      WarehouseProduct product,
      ) {
    final TextEditingController quantityController =
    TextEditingController(text: product.quantity.toString());
    final TextEditingController costPriceController =
    TextEditingController(text: product.costPrice.toString());
    String? errorMessage;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return AlertDialog(
                title: const Text('تعديل المنتج'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomizedInputField(
                      controller: quantityController,
                      labelText: 'الكمية',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    CustomizedInputField(
                      controller: costPriceController,
                      keyboardType: TextInputType.number,
                      labelText: 'سعر التكلفة',
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
                actions: <Widget>[
                  TextButton(
                    child: const Text('إلغاء'),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    child: const Text('تعديل'),
                    onPressed: () {
                      setState(() {
                        errorMessage = null;
                      });

                      int? quantity = int.tryParse(quantityController.text);
                      double? costPrice = double.tryParse(costPriceController.text);

                      if (quantity != null &&
                          quantity > 0 &&
                          costPrice != null &&
                          costPrice > 0) {
                        setState(() {
                          errorMessage = 'يرجى إدخال كمية صالحة.';
                        });
                        return;
                      }

                      if (costPrice == null || costPrice <= 0) {
                        setState(() {
                          errorMessage = 'يرجى إدخال سعر تكلفة صالح.';
                        });
                        return;
                      }

                      provider.updateProductInWarehouse(
                        product,
                        quantity!,
                        costPrice,
                      );
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              );
            });
      },
    );
  }

  void _showAddProductDialog(
      BuildContext context,
      WarehouseProvider provider,
      ) {
    final TextEditingController searchController = TextEditingController();
    final TextEditingController quantityController = TextEditingController();
    final TextEditingController costPriceController = TextEditingController();
    ProductModel? selectedProduct;
    String? errorMessage;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return AlertDialog(
                title: const Text('إضافة منتج إلى المستودع'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selectedProduct == null)
                      Autocomplete<ProductModel>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return const Iterable<ProductModel>.empty();
                          }
                          return [];
                          // Use Provider.of<ProductProvider>(context, listen: false).products instead of GetX
                        },
                        displayStringForOption: (ProductModel option) =>
                        option.name,
                        onSelected: (ProductModel selected) {
                          setState(() {
                            selectedProduct = selected;
                            costPriceController.text =
                                selected.costPrice.toString();
                          });
                        },
                        fieldViewBuilder: (
                            BuildContext context,
                            TextEditingController fieldTextEditingController,
                            FocusNode fieldFocusNode,
                            VoidCallback onFieldSubmitted,
                            ) {
                          searchController.text = fieldTextEditingController.text;
                          return Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: Theme.of(context).colorScheme.primary),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextField(
                                controller: fieldTextEditingController,
                                focusNode: fieldFocusNode,
                                decoration: const InputDecoration(
                                  labelText: 'بحث عن المنتج',
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    if (selectedProduct != null) ...[
                      Text(
                        '${selectedProduct!.name} ',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      CustomizedInputField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        labelText: 'الكمية',
                      ),
                      const SizedBox(height: 10),
                      CustomizedInputField(
                        controller: costPriceController,
                        labelText: 'سعر التكلفة',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                    if (errorMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
                actions: <Widget>[
                  TextButton(
                    child: const Text('إلغاء'),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    onPressed: selectedProduct == null
                        ? null
                        : () {
                      setState(() {
                        errorMessage = null;
                      });

                      int? quantity = int.tryParse(quantityController.text);
                      double? costPrice =
                      double.tryParse(costPriceController.text);

                      if (quantity == null || quantity <= 0) {
                        setState(() {
                          errorMessage = 'يرجى إدخال كمية صالحة.';
                        });
                        return;
                      }

                      if (costPrice == null || costPrice <= 0) {
                        setState(() {
                          errorMessage = 'يرجى إدخال سعر تكلفة صالح.';
                        });
                        return;
                      }

                      provider.addProductToWarehouse(
                          selectedProduct!, quantity, costPrice);
                      Navigator.of(context).pop();
                    },
                    child: const Text('إضافة'),
                  ),
                ],
              );
            });
      },
    );
  }
}