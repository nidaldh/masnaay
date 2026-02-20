import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/utils/barcode_print_util.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class BarcodePrintDialog extends StatefulWidget {
  final ProductModel product;
  final String? initialBarcode;

  const BarcodePrintDialog({
    super.key,
    required this.product,
    this.initialBarcode,
  });

  @override
  State<BarcodePrintDialog> createState() => _BarcodePrintDialogState();
}

class _BarcodePrintDialogState extends State<BarcodePrintDialog> {
  String? _selectedBarcode;
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    // Select first barcode or initialBarcode if available
    if (widget.initialBarcode != null) {
      _selectedBarcode = widget.initialBarcode;
    } else if (widget.product.barcodes != null &&
        widget.product.barcodes!.isNotEmpty) {
      _selectedBarcode = widget.product.barcodes!.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Check if product has barcodes
    if (widget.product.barcodes == null || widget.product.barcodes!.isEmpty) {
      return AlertDialog(
        title: Text('printBarcode'.tr()),
        content: Text('noBarcodesAvailable'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancel'.tr()),
          ),
        ],
      );
    }

    return AlertDialog(
      title: Text('printBarcodeLabel'.tr()),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Barcode selection (if multiple)
            if (widget.product.barcodes!.length > 1) ...[
              Text(
                'selectBarcodeToPrint'.tr(),
                style: theme.textTheme.labelLarge,
              ),
              SizedBox(height: Sizes.height_8),
              DropdownButtonFormField<String>(
                value: _selectedBarcode,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                ),
                items: widget.product.barcodes!.map((barcode) {
                  return DropdownMenuItem(
                    value: barcode,
                    child: Text(barcode),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedBarcode = value;
                  });
                },
              ),
              SizedBox(height: Sizes.height_16),
            ] else ...[
              // Show single barcode
              Text(
                'barcode'.tr(),
                style: theme.textTheme.labelLarge,
              ),
              SizedBox(height: Sizes.height_8),
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
                child: Text(
                  _selectedBarcode ?? '',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              SizedBox(height: Sizes.height_16),
            ],

            Text(
              'printerInstructions'.tr(args: [widget.product.name]),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isPrinting ? null : () => Navigator.of(context).pop(),
          child: Text('cancel'.tr()),
        ),
        ElevatedButton(
          onPressed: _isPrinting ? null : _handlePrint,
          child: _isPrinting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colorScheme.onPrimary,
                    ),
                  ),
                )
              : Text('print'.tr()),
        ),
      ],
    );
  }

  Future<void> _handlePrint() async {
    if (_selectedBarcode == null) {
      return;
    }

    setState(() {
      _isPrinting = true;
    });

    try {
      await BarcodePrintUtil.printWithSystemDialog(
        context: context,
        product: widget.product,
        barcode: _selectedBarcode!,
      );

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Error is already handled in BarcodePrintUtil
    } finally {
      if (mounted) {
        setState(() {
          _isPrinting = false;
        });
      }
    }
  }
}
