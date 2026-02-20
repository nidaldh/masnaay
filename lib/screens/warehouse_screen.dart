import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/controllers/warehouse_controller.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';
import 'package:stocktaking/screens/base_screen.dart';

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key});

  @override
  _WarehouseScreenState createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen> {
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final WarehouseController controller = Get.put(WarehouseController());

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
                    controller.filterProductsByName('');
                  },
                ),
              ),
              onChanged: (value) {
                controller.filterProductsByName(value);
              },
            ),
          ),
          Expanded(
            child: GetBuilder<WarehouseController>(
              id: 'warehouseProducts',
              builder: (controller) {
                if (controller.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.filteredWarehouseProducts.isEmpty) {
                  return const Center(
                      child: Text('لا توجد منتجات في المستودع.'));
                }
                return ListView.builder(
                  itemCount: controller.filteredWarehouseProducts.length,
                  itemBuilder: (context, index) {
                    TiresAndRepairsProductModel product =
                    controller.filteredWarehouseProducts.elementAt(index)
                    as TiresAndRepairsProductModel;
                    int quantity = product.quantity;
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(child: Text('$quantity')),
                        title: Text(
                          '${product.name} / ${product.brandName} / ${product.status.name}',
                        ),
                        subtitle: Text('سعر التكلفة: ${product.costPrice}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                _showEditProductDialog(context, controller, product);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.move_up),
                              onPressed: () {
                                _showMoveQuantityDialog(
                                    context, controller, product, quantity);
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
            _showAddProductDialog(context, controller);
          },
          child: const Icon(Icons.add),
        ),
      ],
    );
  }

  void _showMoveQuantityDialog(
      BuildContext context,
      WarehouseController controller,
      TiresAndRepairsProductModel product,
      int maxQuantity,
      ) {
    final TextEditingController quantityController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('حدد الكمية المراد نقلها'),
          content: TextField(
            controller: quantityController,
            decoration: const InputDecoration(
              labelText: 'الكمية',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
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
                int? quantity = int.tryParse(quantityController.text);
                if (quantity != null && quantity > 0 && quantity <= maxQuantity) {
                  controller.moveProductToMainList(product, quantity);
                  Navigator.of(context).pop();
                } else {
                  // Show error message
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showEditProductDialog(
      BuildContext context,
      WarehouseController controller,
      TiresAndRepairsProductModel product,
      ) {
    final TextEditingController quantityController = TextEditingController(text: product.quantity.toString());
    final TextEditingController costPriceController = TextEditingController(text: product.costPrice.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تعديل المنتج'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'الكمية',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: costPriceController,
                decoration: const InputDecoration(
                  labelText: 'سعر التكلفة',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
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
                int? quantity = int.tryParse(quantityController.text);
                double? costPrice = double.tryParse(costPriceController.text);
                if (quantity != null && quantity > 0 && costPrice != null && costPrice > 0) {
                  controller.updateProductInWarehouse(product, quantity, costPrice);
                  Navigator.of(context).pop();
                } else {
                  // Show error message
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showAddProductDialog(
      BuildContext context,
      WarehouseController controller,
      ) {
    final TextEditingController searchController = TextEditingController();
    final TextEditingController quantityController = TextEditingController();
    final TextEditingController costPriceController = TextEditingController();
    TiresAndRepairsProductModel? selectedProduct;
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
                      Autocomplete<TiresAndRepairsProductModel>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return const Iterable<TiresAndRepairsProductModel>.empty();
                          }
                          return Get.find<ProductController>()
                              .products
                              .whereType<TiresAndRepairsProductModel>()
                              .where((TiresAndRepairsProductModel product) {
                            return product.name
                                .toLowerCase()
                                .contains(textEditingValue.text.toLowerCase());
                          });
                        },
                        displayStringForOption: (TiresAndRepairsProductModel option) =>
                        '${option.name} / ${option.brandName} / ${option.status.name}',
                        onSelected: (TiresAndRepairsProductModel selected) {
                          setState(() {
                            selectedProduct = selected;
                            costPriceController.text = selected.costPrice.toString();
                          });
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
                            decoration: const InputDecoration(
                              labelText: 'بحث عن المنتج',
                              border: OutlineInputBorder(),
                            ),
                          );
                        },
                      ),
                    if (selectedProduct != null) ...[
                      Text(
                        '${selectedProduct!.name} / ${selectedProduct!.brandName} / ${selectedProduct!.status.name}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: quantityController,
                        decoration: const InputDecoration(
                          labelText: 'الكمية',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: costPriceController,
                        decoration: const InputDecoration(
                          labelText: 'سعر التكلفة',
                          border: OutlineInputBorder(),
                        ),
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

                      controller.addProductToWarehouse(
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