import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet.dart';
import 'package:mahaly/widgets/sales/invoice_table.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class DesktopSaleLayout extends StatelessWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final MobileScannerController cameraController;

  const DesktopSaleLayout({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.cameraController,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: ResponsiveUtils.getPaddingForScreenType(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left panel - Product selection and order summary
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildProductSelectionCard(context),
                SizedBox(height: Sizes.height_16),
                _buildOrderSummaryCard(context),
              ],
            ),
          ),

          SizedBox(width: Sizes.width_16),

          // Right panel - Cart
          Expanded(
            flex: 8,
            child: _buildCartCard(context),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSelectionCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                context, 'اختيار المنتجات', Icons.shopping_bag_outlined),
            SizedBox(height: Sizes.height_16),
            _buildSearchBar(context),
            SizedBox(height: Sizes.height_16),
            _buildDiscountField(context),
            SizedBox(height: Sizes.height_16),
            _buildErrorMessages(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummaryCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                context, 'ملخص الطلب', Icons.receipt_long_outlined),
            SizedBox(height: Sizes.height_16),
            Consumer<SalesProvider>(
              builder: (context, salesProvider, _) {
                if (salesProvider.selectedProducts.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Center(
                      child: Text(
                        'لم يتم إضافة منتجات بعد',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.5),
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    _buildSummaryItem(
                      context,
                      'عدد المنتجات:',
                      '${salesProvider.selectedProducts.length}',
                    ),
                    _buildSummaryItem(
                      context,
                      'المجموع الفرعي:',
                      numberFormatter.format(salesProvider.getTotalPrice),
                    ),
                    if (salesProvider.discountAmount > 0)
                      _buildSummaryItem(
                        context,
                        'الخصم:',
                        numberFormatter.format(salesProvider.discountAmount),
                        isDiscount: true,
                      ),
                    Divider(height: 24),
                    _buildSummaryItem(
                      context,
                      'الإجمالي:',
                      numberFormatter.format(salesProvider.netTotalPrice),
                      isTotal: true,
                    ),
                    SizedBox(height: Sizes.height_20),
                    _buildSaleButton(context, salesProvider),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(BuildContext context, String label, String value,
      {bool isTotal = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? Sizes.textSize_16 : Sizes.textSize_14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? Sizes.textSize_16 : Sizes.textSize_14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isDiscount
                  ? Colors.red
                  : isTotal
                      ? Theme.of(context).colorScheme.primary
                      : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                context, 'سلة المشتريات', Icons.shopping_cart_outlined),
            SizedBox(height: Sizes.height_16),
            Expanded(
              child: _buildProductsList(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
        SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Consumer<SalesProvider>(
      builder: (context, salesProvider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(Sizes.radius_8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  BarcodeScannerIconButton(
                    onBarcodeDetected: (barcode) {
                      try {
                        final product =
                            context.read<ProductProvider>().products.firstWhere(
                                  (product) =>
                                      product.barcodes!.contains(barcode),
                                );
                        salesProvider.addProduct(product);
                      } catch (e) {
                        print(e.toString());
                      }
                    },
                  ),
                  Expanded(
                    child: ProductAutocompleteField<ProductModel>(
                      searchController: searchController,
                      onSelected: (selectedProduct) {
                        salesProvider.addProduct(selectedProduct);
                        FocusScope.of(context).unfocus();
                      },
                      displayStringForOption: (option) =>
                          "${option.name}${invoiceAttributes.map((attribute) {
                        if (option.attributes[attribute.key] == null) {
                          return '';
                        }
                        final value = option.attributes[attribute.key];
                        return " /$value";
                      }).join('  ')}",
                      filterOption: (product, text) {
                        if (product.quantity == 0) return false;
                        return product.name
                            .toLowerCase()
                            .contains(text.toLowerCase());
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: Sizes.height_12),
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'اختر منتجًا من القائمة أو امسح الباركود لإضافته',
                    style: TextStyle(
                      fontSize: Sizes.textSize_12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildDiscountField(BuildContext context) {
    return Consumer<SalesProvider>(
      builder: (context, salesProvider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.discount_outlined,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                SizedBox(width: 8),
                Text(
                  'إضافة خصم',
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_8),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: salesProvider.discountAmountController,
              builder: (context, value, child) {
                return CustomizedInputField(
                  controller: salesProvider.discountAmountController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    hintText: 'أدخل قيمة الخصم',
                    prefixIcon: Icon(Icons.money),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (_){
                    salesProvider.notifyListeners();
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorMessages(BuildContext context) {
    return Consumer<SalesProvider>(
      builder: (context, salesProvider, _) {
        if (salesProvider.errorMessages != null) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      salesProvider.errorMessages!,
                      style: TextStyle(color: Colors.red.shade800),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return SizedBox();
      },
    );
  }

  Widget _buildProductsList(BuildContext context) {
    return Consumer<SalesProvider>(
      builder: (context, salesProvider, child) {
        if (salesProvider.selectedProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 48,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                ),
                SizedBox(height: Sizes.height_16),
                Text(
                  'لا توجد منتجات مضافة',
                  style: TextStyle(
                    fontSize: Sizes.textSize_16,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
                ),
                SizedBox(height: Sizes.height_8),
                Text(
                  'استخدم حقل البحث لإضافة منتجات إلى السلة',
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.4),
                  ),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            if (salesProvider.errorMessages != null)
              Card(
                color: Colors.red.withAlpha(200),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                ),
                margin: EdgeInsets.only(bottom: Sizes.height_16),
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_16),
                  child: Text(
                    salesProvider.errorMessages!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Sizes.textSize_14,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: InvoiceTable<ProductModel>(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSaleButton(BuildContext context, SalesProvider salesProvider) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: Sizes.height_50,
      child: ElevatedButton.icon(
        onPressed: salesProvider.selectedProducts.isEmpty ||
                salesProvider.isLoading
            ? null
            : () async {
                if (salesProvider.validatePayment(validateProductOnly: true)) {
                  // Show bottom sheet similar to what Footer would do
                  await _showConfirmationBottomSheet(context, salesProvider);
                }
              },
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_15),
          ),
          backgroundColor: salesProvider.selectedProducts.isEmpty
              ? colorScheme.surfaceContainerHighest
              : colorScheme.primaryContainer,
        ),
        icon: Icon(
          Icons.shopping_cart_checkout,
          color: colorScheme.onPrimaryContainer,
          size: Sizes.iconSize_20,
        ),
        label: salesProvider.isLoading
            ? SizedBox(
                height: Sizes.height_25,
                width: Sizes.width_20,
                child: CircularProgressIndicator(
                    strokeWidth: Sizes.size_5,
                    color: colorScheme.onPrimaryContainer),
              )
            : Text(
                'تأكيد البيع',
                style: TextStyle(
                  fontSize: Sizes.textSize_16,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
      ),
    );
  }

  Future<void> _showConfirmationBottomSheet(
      BuildContext context, SalesProvider salesProvider) async {
    // Use the existing ConfirmBottomSheet from the widgets/sales directory
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Sizes.radius_15),
        ),
      ),
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: const ConfirmBottomSheet(),
        ),
      ),
    );
  }
}
