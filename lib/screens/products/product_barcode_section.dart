import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class ProductBarcodeSection extends StatefulWidget {
  final List<String> initialBarcodes;
  final bool initialEnabled;
  final Function(bool) onEnabledChanged;
  final Function(List<String>) onBarcodesChanged;
  final String? error;

  const ProductBarcodeSection({
    super.key,
    this.initialBarcodes = const [],
    this.initialEnabled = false,
    required this.onEnabledChanged,
    required this.onBarcodesChanged,
    this.error,
  });

  @override
  _ProductBarcodeSectionState createState() => _ProductBarcodeSectionState();
}

class _ProductBarcodeSectionState extends State<ProductBarcodeSection> {
  late bool _enableBarcodes;
  late List<String> _barcodes;
  final barcodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _enableBarcodes = widget.initialEnabled;
    _barcodes = List<String>.from(widget.initialBarcodes);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('الباركود'),
        Card(
          elevation: Sizes.elevation_1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text(
                  'تفعيل الباركود',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: const Text('إضافة باركود للمنتج'),
                value: _enableBarcodes,
                activeColor: theme.primaryColor,
                inactiveTrackColor: Colors.grey[300],
                contentPadding:
                    EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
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
                  labelText: 'الباركود',
                  controller: barcodeController,
                  hintText: 'أدخل الباركود',
                ),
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
          if (_barcodes.isNotEmpty) _buildBarcodeList(),
        ],
      ),
    );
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
            // dense: true,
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
    if (barcodeController.text.isNotEmpty) {
      setState(() {
        if (!_barcodes.contains(barcodeController.text)) {
          _barcodes.add(barcodeController.text);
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

  @override
  void dispose() {
    barcodeController.dispose();
    super.dispose();
  }
}
