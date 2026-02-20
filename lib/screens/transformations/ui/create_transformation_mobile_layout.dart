import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/screens/transformations/create_transformation_screen.dart'; // For TransformationItem
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';

class CreateTransformationMobileLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final DateTime selectedDate;
  final Function(BuildContext) selectDate;
  final TextEditingController notesController;
  final List<TransformationItem> inputs;
  final List<TransformationItem> outputs;
  final VoidCallback addInputRow;
  final ValueChanged<int> removeInputRow;
  final VoidCallback addOutputRow;
  final ValueChanged<int> removeOutputRow;
  final bool isLoading;
  final VoidCallback submitForm;
  final String? generalError;
  final String? inputError;
  final String? outputError;
  final Function(String?, {bool isRequired, bool allowZero})
      validateDouble; // Pass validator
  final Function(ProductModel, TransformationItem)
      onProductSelected; // Added missing field

  const CreateTransformationMobileLayout({
    super.key,
    required this.formKey,
    required this.selectedDate,
    required this.selectDate,
    required this.notesController,
    required this.inputs,
    required this.outputs,
    required this.addInputRow,
    required this.removeInputRow,
    required this.addOutputRow,
    required this.removeOutputRow,
    required this.isLoading,
    required this.submitForm,
    this.generalError,
    this.inputError,
    this.outputError,
    required this.validateDouble,
    required this.onProductSelected, // Added missing constructor parameter
  });

  // Helper widget to display errors (moved from state)
  Widget _buildErrorContainer(BuildContext context, String? errorMessage) {
    if (errorMessage == null || errorMessage.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      margin: EdgeInsets.only(bottom: Sizes.height_8),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: Sizes.iconSize_20),
          SizedBox(width: Sizes.width_8),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Builder for Product Sections (moved from state)
  Widget _buildProductSection({
    required BuildContext context, // Need context here now
    required String title,
    required List<TransformationItem> items,
    required VoidCallback onAddRow,
    required ValueChanged<int> onRemoveRow,
    required Function(ProductModel, TransformationItem)
        onProductSelected, // Callback for selection
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: onAddRow,
            ),
          ],
        ),
        SizedBox(height: Sizes.height_8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              margin: EdgeInsets.only(bottom: Sizes.paddingAll_8),
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ProductAutocompleteField<ProductModel>(
                        searchController: item.searchController,
                        selectedProduct: item.selectedProduct,
                        displayStringForOption: (ProductModel product) =>
                            product.name,
                        filterOption: (ProductModel product, String query) {
                          final queryLower = query.toLowerCase();
                          final nameMatch =
                              product.name.toLowerCase().contains(queryLower);
                          final barcodeMatch = product.barcodes?.any(
                                  (barcode) => barcode
                                      .toLowerCase()
                                      .contains(queryLower)) ??
                              false;
                          return nameMatch || barcodeMatch;
                        },
                        onSelected: (ProductModel product) {
                          onProductSelected(product, item); // Use callback
                          FocusScope.of(context).nextFocus();
                        },
                      ),
                    ),
                    SizedBox(width: Sizes.width_8),
                    Expanded(
                      flex: 2,
                      child: CustomizedInputField(
                        controller: item.quantityController,
                        labelText: 'الكمية',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        validator: (value) => validateDouble(value,
                            isRequired: true, allowZero: false),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.remove_circle,
                          color: Theme.of(context).colorScheme.error),
                      onPressed:
                          items.length > 1 ? () => onRemoveRow(index) : null,
                      tooltip: items.length > 1
                          ? 'إزالة العنصر'
                          : 'لا يمكن إزالة آخر عنصر',
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Error Containers
            if (generalError != null)
              _buildErrorContainer(context, generalError),
            if (inputError != null) _buildErrorContainer(context, inputError),
            if (outputError != null) _buildErrorContainer(context, outputError),

            // Date Selection
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('تاريخ التحويل:',
                    style: Theme.of(context).textTheme.titleMedium),
                TextButton(
                  onPressed: () => selectDate(context),
                  child: Text(DateFormat('yyyy-MM-dd').format(selectedDate)),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            // Notes
            CustomizedInputField(
              controller: notesController,
              labelText: 'ملاحظات (اختياري)',
              maxLines: 3,
            ),
            SizedBox(height: Sizes.height_20),

            // Input Products Section
            _buildProductSection(
                context: context,
                title: 'المنتجات المدخلة',
                items: inputs,
                onAddRow: addInputRow,
                onRemoveRow: removeInputRow,
                onProductSelected: onProductSelected // Pass the callback down
                ),
            SizedBox(height: Sizes.height_20),

            // Output Products Section
            _buildProductSection(
                context: context,
                title: 'المنتجات المخرجة',
                items: outputs,
                onAddRow: addOutputRow,
                onRemoveRow: removeOutputRow,
                onProductSelected: onProductSelected // Pass the callback down
                ),
            SizedBox(height: Sizes.height_30),

            // Submit Button
            Center(
              child: ElevatedButton(
                onPressed: isLoading ? null : submitForm,
                child: isLoading
                    ? SizedBox(
                        width: Sizes.iconSize_20,
                        height: Sizes.iconSize_20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('إنشاء التحويل'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
