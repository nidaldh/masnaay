import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:barcode_widget/barcode_widget.dart' as bw;

class BarcodePrintUtil {
  /// Print barcode for a product using the system print dialog
  static Future<void> printWithSystemDialog({
    required BuildContext context,
    required ProductModel product,
    required String barcode,
  }) async {
    try {
      // Load Arabic supported fonts
      final regularFontData =
          await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
      final boldFontData = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');

      final doc = pw.Document();

      doc.addPage(
        pw.Page(
          pageFormat: const PdfPageFormat(
              50 * PdfPageFormat.mm, 25 * PdfPageFormat.mm,
              marginAll: 1 * PdfPageFormat.mm),
          theme: pw.ThemeData.withFont(
            base: pw.Font.ttf(regularFontData),
            bold: pw.Font.ttf(boldFontData),
          ),
          build: (pw.Context context) {
            return pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.start,
              mainAxisSize: pw.MainAxisSize.min,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // Product Name
                pw.Container(
                  height: 5 * PdfPageFormat.mm,
                  width: 48 * PdfPageFormat.mm,
                  child: pw.FittedBox(
                    child: pw.Directionality(
                      textDirection: pw.TextDirection.rtl,
                      child: pw.Text(
                        product.name,
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                pw.SizedBox(height: 0.3 * PdfPageFormat.mm),
                // Price
                pw.Container(
                  height: 5 * PdfPageFormat.mm,
                  width: 48 * PdfPageFormat.mm,
                  child: pw.FittedBox(
                    child: pw.Directionality(
                      textDirection: pw.TextDirection.rtl,
                      child: pw.Text(
                        numberFormatter.format(product.salePrice),
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                pw.SizedBox(height: 0.7 * PdfPageFormat.mm),
                // Barcode Bars
                pw.BarcodeWidget(
                  barcode: _getBarcodeType(barcode),
                  data: barcode,
                  drawText: false,
                  width: 40 * PdfPageFormat.mm,
                  height: 6 * PdfPageFormat.mm,
                ),
                pw.SizedBox(height: 0.2 * PdfPageFormat.mm),
                // Barcode Data Text (explicit height so it gets space and is not clipped)
                pw.Container(
                  height: 2.5 * PdfPageFormat.mm,
                  alignment: pw.Alignment.center,
                  child: pw.Text(
                    barcode,
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) => doc.save(),
        name: '${product.name}_barcode',
      );
    } catch (e) {
      if (context.mounted) {
        errorSnackBar(
          context,
          '${'printerConnectionError'.tr()}: ${e.toString()}',
        );
      }
    }
  }

  static bw.Barcode _getBarcodeType(String barcode) {
    final cleaned = barcode.trim();
    if (RegExp(r'^\d{13}$').hasMatch(cleaned)) {
      return bw.Barcode.ean13();
    }
    if (RegExp(r'^\d{8}$').hasMatch(cleaned)) {
      return bw.Barcode.ean8();
    }
    return bw.Barcode.code128();
  }

  /// Disconnect from printer (kept for backward compatibility or if needed)
  static Future<void> disconnectPrinter() async {
    // No-op for system dialog
  }
}
