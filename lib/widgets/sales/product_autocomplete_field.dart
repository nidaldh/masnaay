import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product/product_model.dart';
import '../../providers/product_provider.dart';
import '../../utils/sizes.dart';

class ProductAutocompleteField<T> extends StatefulWidget {
  final TextEditingController searchController;
  final void Function(ProductModel) onSelected;
  final String Function(ProductModel) displayStringForOption;
  final bool Function(ProductModel, String) filterOption;
  final ProductModel? selectedProduct;

  const ProductAutocompleteField({
    super.key,
    required this.searchController,
    required this.onSelected,
    required this.displayStringForOption,
    required this.filterOption,
    this.selectedProduct,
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
        widget.searchController.clear();
      }
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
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
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.primary),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      child: Autocomplete<ProductModel>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (textEditingValue.text.isEmpty) {
            return const Iterable<ProductModel>.empty();
          }
          return products.where((ProductModel product) {
            return widget.filterOption(product, textEditingValue.text);
          });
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
          widget.searchController.text = fieldTextEditingController.text;
          return TextField(
            controller: fieldTextEditingController,
            focusNode: fieldFocusNode,
            autofocus: true,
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
      ),
    );
  }
}
