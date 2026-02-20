import 'package:flutter/material.dart';
import 'package:mahaly/models/product/new_product_model.dart';

class ProductAutocompleteField<T> extends StatefulWidget {
  final List<NewProductModel> products;
  final TextEditingController searchController;
  final void Function(NewProductModel) onSelected;
  final String Function(NewProductModel) displayStringForOption;
  final bool Function(NewProductModel, String) filterOption;

  const ProductAutocompleteField({
    super.key,
    required this.products,
    required this.searchController,
    required this.onSelected,
    required this.displayStringForOption,
    required this.filterOption,
  });

  @override
  State<ProductAutocompleteField<T>> createState() =>
      _ProductAutocompleteFieldState<T>();
}

class _ProductAutocompleteFieldState<T>
    extends State<ProductAutocompleteField<T>> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.primary),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(8.0),
      child: Autocomplete<NewProductModel>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (textEditingValue.text.isEmpty) {
            return Iterable<NewProductModel>.empty();
          }
          return widget.products.where((NewProductModel product) {
            return widget.filterOption(product, textEditingValue.text);
          });
        },
        displayStringForOption: widget.displayStringForOption,
        onSelected: (NewProductModel selectedProduct) {
          widget.onSelected(selectedProduct);
        },
        fieldViewBuilder: (
          BuildContext context,
          TextEditingController fieldTextEditingController,
          FocusNode fieldFocusNode,
          VoidCallback onFieldSubmitted,
        ) {
          widget.searchController.text = fieldTextEditingController.text;
          return TextField(
            controller: fieldTextEditingController,
            focusNode: fieldFocusNode,
            autofocus: false,
            onTapOutside: (_) {
              // FocusScope.of(context).unfocus();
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
