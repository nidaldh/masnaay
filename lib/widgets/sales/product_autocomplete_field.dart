import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product/product_model.dart';
import '../../providers/product_provider.dart';

class ProductAutocompleteField<T> extends StatefulWidget {
  final TextEditingController searchController;
  final void Function(ProductModel) onSelected;
  final String Function(ProductModel) displayStringForOption;
  final bool checkAvailability;
  final ProductModel? selectedProduct;
  final bool enabled; // Added enabled property

  const ProductAutocompleteField({
    super.key,
    required this.searchController,
    required this.onSelected,
    required this.displayStringForOption,
    this.checkAvailability = false,
    this.selectedProduct,
    this.enabled = true, // Default to true
  });

  @override
  State<ProductAutocompleteField<T>> createState() =>
      _ProductAutocompleteFieldState<T>();
}

class _ProductAutocompleteFieldState<T>
    extends State<ProductAutocompleteField<T>> {
  final FocusNode _focusNode = FocusNode();
  bool _isSearching = false;
  late TextEditingController _fieldController;

  @override
  void initState() {
    super.initState();
    _isSearching = widget.selectedProduct == null;
    _fieldController = TextEditingController();
    widget.searchController.addListener(_onParentControllerChanged);
  }

  void _onParentControllerChanged() {
    // Sync external changes (e.g. clear) to the internal controller
    if (_fieldController.text != widget.searchController.text) {
      _fieldController.text = widget.searchController.text;
      _fieldController.selection = TextSelection.fromPosition(
          TextPosition(offset: _fieldController.text.length));
    }
  }

  @override
  void didUpdateWidget(ProductAutocompleteField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedProduct != widget.selectedProduct) {
      setState(() {
        _isSearching = widget.selectedProduct == null;
      });
      if (_isSearching) {
        _fieldController.clear();
        // widget.searchController.clear(); // Already synced via listener or onChanged
      }
    }
  }

  @override
  void dispose() {
    widget.searchController.removeListener(_onParentControllerChanged);
    _focusNode.dispose();
    // _fieldController is managed by Autocomplete (if from builder) or us (if init).
    // Since we overwrite it with builder's controller, we shouldn't dispose it if it's not ours.
    // But the initial one is ours.
    // However, Autocomplete disposes its own controller.
    super.dispose();
  }

  void _handleProductSelected(ProductModel? product) {
    if (product == null) {
      setState(() {
        _isSearching = true;
        _fieldController.clear();
        widget.searchController.clear();
      });
    } else {
      widget.onSelected(product);
      setState(() {
        _isSearching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>().products;

    return Autocomplete<ProductModel>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<ProductModel>.empty();
        }
        if (widget.checkAvailability) {
          products.retainWhere((product) => product.quantity > 0);
        }
        final searchWords = textEditingValue.text
            .toLowerCase()
            .split(' ')
            .where((word) => word.isNotEmpty)
            .toList();

        final nameFilteredProducts = products.where((product) {
          final productName = product.name.toLowerCase();
          // Check if all search words exist in the product name
          return searchWords.every((word) => productName.contains(word));
        }).toList();

        final barcodeFilteredProducts =
            filterProductsByBarcode(products, textEditingValue.text);

        // Combine results (distinct)
        return (nameFilteredProducts + barcodeFilteredProducts)
            .toSet()
            .toList();
      },
      displayStringForOption: widget.displayStringForOption,
      onSelected: _handleProductSelected,
      fieldViewBuilder: (
        BuildContext context,
        TextEditingController fieldTextEditingController,
        FocusNode fieldFocusNode,
        VoidCallback onFieldSubmitted,
      ) {
        _fieldController = fieldTextEditingController;
        // Sync initial value if needed, but be careful of loops.
        // widget.searchController.text = fieldTextEditingController.text;

        return TextField(
          controller: fieldTextEditingController,
          focusNode: fieldFocusNode,
          autofocus: true,
          enabled: widget.enabled, // Pass enabled to TextField
          onChanged: (value) {
            // Sync user input to parent controller
            if (widget.searchController.text != value) {
              widget.searchController.text = value;
            }
          },
          onTapOutside: (_) {
            fieldFocusNode.unfocus();
          },
          decoration: InputDecoration(
            labelText: 'بحث عن المنتج',
            border: InputBorder.none,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                fieldTextEditingController.clear();
                widget.searchController.clear();
              },
            ),
          ),
        );
      },
    );
  }
}
