import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/services/thermal_printer_service.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class BarcodePrintUtil {
  static final ThermalPrinterService _printerService = ThermalPrinterService();

  /// Print barcode for a product
  static Future<void> printProductBarcode({
    required BuildContext context,
    required ProductModel product,
    required String barcode,
    required PrinterConnectionType connectionType,
    String? bluetoothAddress,
    String? networkIP,
    int? networkPort,
    String? usbPort,
  }) async {
    try {
      // Show loading message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('connectingToPrinter'.tr()),
            duration: const Duration(seconds: 2),
          ),
        );
      }

      // Print the barcode label
      await _printerService.printBarcodeLabel(
        barcode: barcode,
        productName: product.name,
        connectionType: connectionType,
        bluetoothAddress: bluetoothAddress,
        networkIP: networkIP,
        networkPort: networkPort,
        usbPort: usbPort,
      );

      // Show success message
      if (context.mounted) {
        successSnackBar(context, 'barcodePrintedSuccessfully'.tr());
      }
    } catch (e) {
      // Show error message
      if (context.mounted) {
        errorSnackBar(
          context,
          '${'printerConnectionError'.tr()}: ${e.toString()}',
        );
      }
    }
  }

  /// Disconnect from printer
  static Future<void> disconnectPrinter() async {
    await _printerService.disconnect();
  }
}

