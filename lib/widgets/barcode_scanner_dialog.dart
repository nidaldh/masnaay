import 'package:flutter/material.dart';
import 'package:mahaly/const/common.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

Future<void> showBarcodeScannerDialog({
  required BuildContext context,
  required Function(String) onBarcodeDetected,
}) async {
  final MobileScannerController cameraController = MobileScannerController();

  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: Sizes.width_300,
          height: Sizes.height_300,
          child: MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  onBarcodeDetected(barcode.rawValue!);
                  Navigator.pop(context);
                  return;
                }
              }
            },
          ),
        ),
      );
    },
  );
}

class BarcodeScannerIconButton extends StatelessWidget {
  final Function(String) onBarcodeDetected;

  const BarcodeScannerIconButton({
    super.key,
    required this.onBarcodeDetected,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = isMobileDevice(context);
    if (!isMobile) {
      return const SizedBox.shrink();
    }
    return IconButton(
      icon: const Icon(Icons.barcode_reader),
      onPressed: () async {
        await showBarcodeScannerDialog(
          context: context,
          onBarcodeDetected: onBarcodeDetected,
        );
      },
    );
  }
}
