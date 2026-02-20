import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:mahaly/widgets/sales/footer.dart';
import 'package:mahaly/widgets/sales/invoice_table.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:mahaly/widgets/sales/sales_type_toggle.dart';
import 'package:mahaly/widgets/sales/sales_manual_entry_fields.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class MobileSaleLayout extends StatelessWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final MobileScannerController cameraController;
  final dynamic orderId;

  const MobileSaleLayout({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.cameraController,
    this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Sizes.height_8,
        children: [
          // Sales Type Toggle
          Consumer<SalesProvider>(
            builder: (context, salesProvider, _) {
              return SalesTypeToggle(
                provider: salesProvider,
                isCompact: true,
              );
            },
          ),

          // Conditional content based on hasProducts state
          Consumer<SalesProvider>(
            builder: (context, salesProvider, _) {
              if (!salesProvider.hasProducts) {
                // Manual entry mode
                return Column(
                  children: [
                    // Manual entry information card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.edit_note,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                SizedBox(width: Sizes.width_8),
                                Text(
                                  'manualEntryMode'.tr(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            SizedBox(height: Sizes.height_8),
                            Text(
                              'salesEnterTotalAndNotes'.tr(),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: Sizes.height_6),

                    // Manual entry fields
                    SalesManualEntryFields(
                      provider: salesProvider,
                    ),
                    Footer(
                      salesProvider: salesProvider,
                      orderId: orderId,
                    ),
                  ],
                );
              } else {
                // Products mode
                return Column(
                  children: [
                    _buildSearchBar(context),
                    _buildErrorMessages(context),
                    _buildProductsList(context),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Consumer<SalesProvider>(
      builder: (context, salesProvider, _) {
        return Row(
          children: [
            BarcodeScannerIconButton(onBarcodeDetected: (barcode) {
              try {
                final product =
                    context.read<ProductProvider>().products.firstWhere(
                          (product) => product.barcodes!.contains(barcode),
                        );
                salesProvider.addProduct(product);
              } catch (e) {
                print(e.toString());
              }
            }),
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
                checkAvailability: true,
              ),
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
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
    return SizedBox(
      child: Consumer<SalesProvider>(
        builder: (context, salesProvider, child) {
          if (salesProvider.selectedProducts.isEmpty) {
            return Center(
              child: Text('emptyCart'.tr()),
            );
          }
          return Column(
            children: [
              if (salesProvider.errorMessages != null)
                Card(
                  color: Colors.red.withValues(alpha: 0.8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_10)),
                  margin: EdgeInsets.zero,
                  child: Padding(
                      padding: EdgeInsets.all(Sizes.paddingAll_16),
                      child: Text(
                        salesProvider.errorMessages!,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Sizes.textSize_14,
                        ),
                      )),
                ),
              InvoiceTable<ProductModel>(),
              Footer(
                salesProvider: salesProvider,
                orderId: orderId,
              ),
            ],
          );
        },
      ),
    );
  }
}
