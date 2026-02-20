import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/sales/mobile_wizard/mobile_sale_wizard.dart';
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
    return Consumer<SalesProvider>(
      builder: (context, salesProvider, _) {
        return MobileSaleWizard(
          searchController: searchController,
          invoiceAttributes: invoiceAttributes,
          cameraController: cameraController,
          provider: salesProvider,
          orderId: orderId,
        );
      },
    );
  }
}
