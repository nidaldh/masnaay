import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/screens/transformations/create_transformation_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';

class CreateTransformationDesktopLayout extends StatelessWidget {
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
      onInputProductSelected; // Specific callback for input
  final Function(ProductModel, TransformationItem)
      onOutputProductSelected; // Specific callback for output

  const CreateTransformationDesktopLayout({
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
    required this.onInputProductSelected,
    required this.onOutputProductSelected,
  });

  // Helper widget to display errors with improved styling
  Widget _buildErrorContainer(BuildContext context, String? errorMessage) {
    if (errorMessage == null || errorMessage.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      margin: EdgeInsets.only(bottom: Sizes.height_12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade300),
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.red.shade100.withOpacity(0.3),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: Sizes.iconSize_24),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(
                  color: Colors.red.shade800, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Builder for section headers with improved styling
  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    return Container(
      margin: EdgeInsets.only(bottom: Sizes.height_16),
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).primaryColor,
            size: Sizes.iconSize_24,
          ),
          SizedBox(width: Sizes.width_8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
          ),
        ],
      ),
    );
  }

  // Improved Widget Builder for Product Sections
  Widget _buildProductSection({
    required BuildContext context,
    required String title,
    required List<TransformationItem> items,
    required VoidCallback onAddRow,
    required ValueChanged<int> onRemoveRow,
    required Function(ProductModel, TransformationItem) onProductSelected,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: Sizes.height_16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, color: Theme.of(context).primaryColor),
                    SizedBox(width: Sizes.width_8),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade100,
                    foregroundColor: Colors.green.shade800,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_12,
                      vertical: Sizes.paddingAll_8,
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('إضافة'),
                  onPressed: onAddRow,
                ),
              ],
            ),
            Divider(height: Sizes.height_24),
            // Use ListView.builder for dynamic rows
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                if (index >= items.length) return const SizedBox.shrink();

                final item = items[index];
                // Skip disposed items
                if (item.isDisposed) return const SizedBox.shrink();

                return Card(
                  margin: EdgeInsets.only(bottom: Sizes.paddingAll_12),
                  elevation: 0,
                  color: Theme.of(context).colorScheme.surface.withOpacity(0.7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                    side: BorderSide(
                      color: Theme.of(context).dividerColor,
                      width: 1.0,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(Sizes.paddingAll_12),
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
                              final nameMatch = product.name
                                  .toLowerCase()
                                  .contains(queryLower);
                              final barcodeMatch = product.barcodes?.any(
                                      (barcode) => barcode
                                          .toLowerCase()
                                          .contains(queryLower)) ??
                                  false;
                              return nameMatch || barcodeMatch;
                            },
                            onSelected: (ProductModel product) {
                              if (!item.isDisposed) {
                                onProductSelected(product, item);
                                FocusScope.of(context).nextFocus();
                              }
                            },
                          ),
                        ),
                        SizedBox(width: Sizes.width_12),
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
                        SizedBox(width: Sizes.width_8),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          onPressed: items.length > 1
                              ? () {
                                  if (!item.isDisposed) {
                                    onRemoveRow(index);
                                  }
                                }
                              : null,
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: formKey,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header and description
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: Sizes.height_24),
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(Sizes.radius_10),
                border: Border.all(
                  color: theme.primaryColor.withOpacity(0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إنشاء تحويل جديد',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                    ),
                  ),
                  SizedBox(height: Sizes.height_8),
                  Text(
                    'يُمكنك تحويل المنتجات من صنف إلى آخر أو إلى أصناف مختلفة.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color:
                          theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),

            // Error Containers
            if (generalError != null ||
                inputError != null ||
                outputError != null)
              Container(
                margin: EdgeInsets.only(bottom: Sizes.height_24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (generalError != null)
                      _buildErrorContainer(context, generalError),
                    if (inputError != null)
                      _buildErrorContainer(context, inputError),
                    if (outputError != null)
                      _buildErrorContainer(context, outputError),
                  ],
                ),
              ),

            // Top Details Section: Date and Notes
            Card(
              elevation: 2,
              margin: EdgeInsets.only(bottom: Sizes.height_24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader(
                        context, 'تفاصيل التحويل', Icons.info_outline),
                    SizedBox(height: Sizes.height_16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: DateDropdowns(
                            title: 'تاريخ التحويل',
                            selectedDay: selectedDate.day,
                            selectedMonth: selectedDate.month,
                            selectedYear: selectedDate.year,
                            onDayChanged: (day) => selectDate(context),
                            onMonthChanged: (month) => selectDate(context),
                            onYearChanged: (year) => selectDate(context),
                          ),
                        ),
                        SizedBox(width: Sizes.width_24),
                        Expanded(
                          child: CustomizedInputField(
                            controller: notesController,
                            labelText: 'ملاحظات (اختياري)',
                            maxLines: 3,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Main Content: Input and Output Sections
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Input Products Section
                Expanded(
                  child: _buildProductSection(
                    context: context,
                    title: 'المنتجات المدخلة',
                    items: inputs,
                    onAddRow: addInputRow,
                    onRemoveRow: removeInputRow,
                    onProductSelected: onInputProductSelected,
                    icon: Icons.assignment_turned_in,
                  ),
                ),
                SizedBox(width: Sizes.width_24),
                // Output Products Section
                Expanded(
                  child: _buildProductSection(
                    context: context,
                    title: 'المنتجات المخرجة',
                    items: outputs,
                    onAddRow: addOutputRow,
                    onRemoveRow: removeOutputRow,
                    onProductSelected: onOutputProductSelected,
                    icon: Icons.assignment_return,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_36),

            // Submit Button with improved styling
            Center(
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: theme.primaryColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingAll_40,
                        vertical: Sizes.paddingAll_16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                  ),
                  onPressed: isLoading ? null : submitForm,
                  child: isLoading
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: Sizes.iconSize_20,
                              height: Sizes.iconSize_20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: Sizes.width_12),
                            const Text('جاري المعالجة...'),
                          ],
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_outline,
                                size: Sizes.iconSize_20),
                            SizedBox(width: Sizes.width_8),
                            const Text(
                              'إنشاء التحويل',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
