import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/customized_switch_list_tile.dart';
import 'package:mahaly/services/barcode_generator_service.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/barcode_pdf_service.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductBarcodeSection extends StatefulWidget {
  final List<String> initialBarcodes;
  final bool initialEnabled;
  final Function(bool) onEnabledChanged;
  final Function(List<String>) onBarcodesChanged;
  final String? error;

  final dynamic
      currentProductId; // For excluding current product when checking duplicates
  final String? productName; // Product name for PDF generation
  final double? price; // Price for PDF generation

  const ProductBarcodeSection({
    super.key,
    this.initialBarcodes = const [],
    this.initialEnabled = false,
    required this.onEnabledChanged,
    required this.onBarcodesChanged,
    this.error,
    this.currentProductId,
    this.productName,
    this.price,
  });

  @override
  _ProductBarcodeSectionState createState() => _ProductBarcodeSectionState();
}

class _ProductBarcodeSectionState extends State<ProductBarcodeSection> {
  late bool _enableBarcodes;
  late List<String> _barcodes;
  final TextEditingController barcodeController = TextEditingController();
  bool _isGenerating = false;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _enableBarcodes = widget.initialEnabled;
    _barcodes = List<String>.from(widget.initialBarcodes);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('الباركود'),
        CustomizedSwitchListTile(
          title: 'تفعيل الباركود',
          subtitle: 'إضافة باركود للمنتج',
          value: _enableBarcodes,
          onChanged: (value) {
            setState(() => _enableBarcodes = value);
            widget.onEnabledChanged(value);
          },
        ),
        if (_enableBarcodes) _buildBarcodeFields(),
        if (widget.error != null)
          Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Text(
              widget.error!,
              style: TextStyle(
                color: Colors.red,
                fontSize: Sizes.textSize_14,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: Sizes.textSize_18,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
    );
  }

  Widget _buildBarcodeFields() {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomizedInputField(
                  controller: barcodeController,
                  labelText: 'الباركود',
                  hintText: 'أدخل الباركود',
                ),
              ),
              IconButton(
                icon: _isGenerating
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      )
                    : Icon(Icons.qr_code,
                        color: Theme.of(context).primaryColor),
                onPressed: _isGenerating ? null : _generateBarcode,
                tooltip: 'generateBarcode'.tr(),
              ),
              IconButton(
                icon: Icon(Icons.add_circle,
                    color: Theme.of(context).primaryColor),
                onPressed: _addBarcode,
              ),
              BarcodeScannerIconButton(
                onBarcodeDetected: (barcode) {
                  setState(() {
                    if (!_barcodes.contains(barcode)) {
                      _barcodes.add(barcode);
                      widget.onBarcodesChanged(_barcodes);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('الباركود موجود بالفعل')),
                      );
                    }
                  });
                },
              ),
            ],
          ),
          if (_barcodes.isNotEmpty) ...[
            _buildBarcodeList(),
            SizedBox(height: Sizes.height_16),
            _buildPdfButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildPdfButton() {
    // Only show button if barcodes are enabled and there's at least one barcode
    if (!_enableBarcodes ||
        _barcodes.isEmpty ||
        widget.productName == null ||
        widget.productName!.isEmpty) {
      return const SizedBox.shrink();
    }

    return ElevatedButton.icon(
      onPressed: _isGeneratingPdf ? null : _generateBarcodePdf,
      icon: _isGeneratingPdf
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            )
          : Icon(Icons.picture_as_pdf),
      label: Text('generateBarcodePdf'.tr()),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16,
          vertical: Sizes.paddingAll_12,
        ),
      ),
    );
  }

  Future<void> _generateBarcodePdf() async {
    if (widget.productName == null || widget.productName!.isEmpty) {
      errorSnackBar(context, 'productNameRequiredForPdf'.tr());
      return;
    }

    if (_barcodes.isEmpty) {
      errorSnackBar(context, 'noBarcodesAvailable'.tr());
      return;
    }

    setState(() {
      _isGeneratingPdf = true;
    });

    try {
      await BarcodePdfService.generateAndPrintBarcodePdf(
        productName: widget.productName!,
        barcodes: _barcodes,
        price: widget.price,
      );

      if (mounted) {
        successSnackBar(context, 'barcodePdfGeneratedSuccessfully'.tr());
      }
    } catch (e, s) {
      print(e);
      print(s);
      if (mounted) {
        errorSnackBar(context, 'barcodePdfGenerationFailed'.tr());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingPdf = false;
        });
      }
    }
  }

  Widget _buildBarcodeList() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _barcodes.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(_barcodes[index]),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _removeBarcode(index),
            ),
          );
        },
      ),
    );
  }

  void _addBarcode() {
    final barcodeText = barcodeController.text;
    if (barcodeText.isNotEmpty) {
      setState(() {
        if (!_barcodes.contains(barcodeText)) {
          _barcodes.add(barcodeText);
          widget.onBarcodesChanged(_barcodes);
        }
        barcodeController.clear();
      });
    }
  }

  void _removeBarcode(int index) {
    setState(() {
      _barcodes.removeAt(index);
      widget.onBarcodesChanged(_barcodes);
    });
  }

  Future<void> _generateBarcode() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final productProvider =
          Provider.of<ProductProvider>(context, listen: false);

      // Ensure products are loaded
      if (productProvider.products.isEmpty && !productProvider.isLoading) {
        await productProvider.fetchProducts(showLoading: false);
      }

      // Generate unique barcode
      final generatedBarcode =
          await BarcodeGeneratorService.generateUniqueBarcode(
        allProducts: productProvider.products,
        excludeProductId: widget.currentProductId,
      );

      // Check if it's already in the current product's barcodes
      if (_barcodes.contains(generatedBarcode)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('duplicateBarcodeFound'.tr())),
          );
        }
        // Retry once more
        final retryBarcode =
            await BarcodeGeneratorService.generateUniqueBarcode(
          allProducts: productProvider.products,
          excludeProductId: widget.currentProductId,
        );

        if (mounted) {
          setState(() {
            if (!_barcodes.contains(retryBarcode)) {
              _barcodes.add(retryBarcode);
              barcodeController.text = retryBarcode;
              widget.onBarcodesChanged(_barcodes);
              successSnackBar(context, 'barcodeGenerated'.tr());
            }
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _barcodes.add(generatedBarcode);
            barcodeController.text = generatedBarcode;
            widget.onBarcodesChanged(_barcodes);
            successSnackBar(context, 'barcodeGenerated'.tr());
          });
        }
      }
    } catch (e) {
      if (mounted) {
        errorSnackBar(context, 'barcodeGenerationFailed'.tr());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }
}
