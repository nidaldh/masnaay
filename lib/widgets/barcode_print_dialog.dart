import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/services/thermal_printer_service.dart';
import 'package:mahaly/utils/barcode_print_util.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class BarcodePrintDialog extends StatefulWidget {
  final ProductModel product;

  const BarcodePrintDialog({
    super.key,
    required this.product,
  });

  @override
  State<BarcodePrintDialog> createState() => _BarcodePrintDialogState();
}

class _BarcodePrintDialogState extends State<BarcodePrintDialog> {
  PrinterConnectionType _selectedConnectionType = PrinterConnectionType.bluetooth;
  String? _selectedBarcode;
  String _bluetoothAddress = '';
  String _networkIP = '';
  int _networkPort = 9100;
  String? _selectedUSBPort;
  List<String> _availableUSBPorts = [];
  bool _isLoadingUSBPorts = false;
  bool _isPrinting = false;
  final ThermalPrinterService _printerService = ThermalPrinterService();

  @override
  void initState() {
    super.initState();
    // Select first barcode if available
    if (widget.product.barcodes != null && widget.product.barcodes!.isNotEmpty) {
      _selectedBarcode = widget.product.barcodes!.first;
    }
    // Load USB ports if USB is selected
    _loadUSBPorts();
  }

  Future<void> _loadUSBPorts() async {
    if (_selectedConnectionType == PrinterConnectionType.usb) {
      setState(() {
        _isLoadingUSBPorts = true;
      });
      try {
        final ports = await _printerService.getAvailableUSBPorts();
        setState(() {
          _availableUSBPorts = ports;
          if (ports.isNotEmpty && _selectedUSBPort == null) {
            _selectedUSBPort = ports.first;
          }
          _isLoadingUSBPorts = false;
        });
      } catch (e) {
        setState(() {
          _isLoadingUSBPorts = false;
        });
      }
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
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
                child: Text(
                  _selectedBarcode ?? '',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              SizedBox(height: Sizes.height_16),
            ],

            // Connection type selection
            Text(
              'printerConnectionType'.tr(),
              style: theme.textTheme.labelLarge,
            ),
            SizedBox(height: Sizes.height_8),
            SegmentedButton<PrinterConnectionType>(
              segments: [
                ButtonSegment<PrinterConnectionType>(
                  value: PrinterConnectionType.usb,
                  label: Text('usbConnection'.tr()),
                ),
                ButtonSegment<PrinterConnectionType>(
                  value: PrinterConnectionType.bluetooth,
                  label: Text('bluetoothConnection'.tr()),
                ),
                ButtonSegment<PrinterConnectionType>(
                  value: PrinterConnectionType.network,
                  label: Text('networkConnection'.tr()),
                ),
              ],
              selected: {_selectedConnectionType},
              onSelectionChanged: (Set<PrinterConnectionType> newSelection) {
                setState(() {
                  _selectedConnectionType = newSelection.first;
                });
                // Load USB ports when USB is selected
                if (newSelection.first == PrinterConnectionType.usb) {
                  _loadUSBPorts();
                }
              },
            ),
            SizedBox(height: Sizes.height_16),

            // Connection-specific fields
            if (_selectedConnectionType == PrinterConnectionType.usb) ...[
              if (_isLoadingUSBPorts)
                Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_availableUSBPorts.isEmpty)
                Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_16),
                  child: Text(
                    'noUSBDevicesFound'.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  value: _selectedUSBPort,
                  decoration: InputDecoration(
                    labelText: 'selectUSBDevice'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                  ),
                  items: _availableUSBPorts.map((port) {
                    return DropdownMenuItem(
                      value: port,
                      child: Text(port),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedUSBPort = value;
                    });
                  },
                ),
              SizedBox(height: Sizes.height_16),
            ] else if (_selectedConnectionType == PrinterConnectionType.bluetooth) ...[
              TextField(
                decoration: InputDecoration(
                  labelText: 'bluetoothAddress'.tr(),
                  hintText: '00:11:22:33:44:55',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _bluetoothAddress = value;
                  });
                },
              ),
              SizedBox(height: Sizes.height_16),
            ] else if (_selectedConnectionType == PrinterConnectionType.network) ...[
              TextField(
                decoration: InputDecoration(
                  labelText: 'networkIP'.tr(),
                  hintText: '192.168.1.100',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _networkIP = value;
                  });
                },
              ),
              SizedBox(height: Sizes.height_12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'networkPort'.tr(),
                  hintText: '9100',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    _networkPort = int.tryParse(value) ?? 9100;
                  });
                },
              ),
              SizedBox(height: Sizes.height_16),
            ],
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

    // Validate connection parameters
    if (_selectedConnectionType == PrinterConnectionType.usb) {
      if (_availableUSBPorts.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('noUSBDevicesFound'.tr()),
          ),
        );
        return;
      }
      if (_selectedUSBPort == null || _selectedUSBPort!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('usbPermissionRequired'.tr()),
          ),
        );
        return;
      }
    }

    if (_selectedConnectionType == PrinterConnectionType.bluetooth &&
        _bluetoothAddress.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('bluetoothAddressRequired'.tr()),
        ),
      );
      return;
    }

    if (_selectedConnectionType == PrinterConnectionType.network &&
        _networkIP.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('networkIPRequired'.tr()),
        ),
      );
      return;
    }

    setState(() {
      _isPrinting = true;
    });

    try {
      await BarcodePrintUtil.printProductBarcode(
        context: context,
        product: widget.product,
        barcode: _selectedBarcode!,
        connectionType: _selectedConnectionType,
        bluetoothAddress:
            _selectedConnectionType == PrinterConnectionType.bluetooth
                ? _bluetoothAddress
                : null,
        networkIP: _selectedConnectionType == PrinterConnectionType.network
            ? _networkIP
            : null,
        networkPort: _selectedConnectionType == PrinterConnectionType.network
            ? _networkPort
            : null,
        usbPort: _selectedConnectionType == PrinterConnectionType.usb
            ? _selectedUSBPort
            : null,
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

