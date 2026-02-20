import 'dart:typed_data';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:barcode/barcode.dart';
import 'package:printing/printing.dart';
import 'package:printing/src/fonts/gfonts.dart' as pdf_fonts;
import 'package:mahaly/services/barcode_service.dart' as barcode_service;

class BarcodePdfService {
  /// Generate PDF bytes for barcode labels optimized for thermal printer (80mm width)
  static Future<Uint8List> generateBarcodePdfBytes({
    required String productName,
    required List<String> barcodes,
    double? price,
  }) async {
    final fonts = await _loadFonts();
    final doc = pw.Document();

    // 80mm width for thermal printer (Rongta RP400H)
    // Height will be calculated based on content
    final pageFormat = PdfPageFormat(
      80 * PdfPageFormat.mm,
      double.infinity, // Height will be auto-calculated
      marginAll: 4 * PdfPageFormat.mm,
    );

    // Build barcode labels
    final List<pw.Widget> labelWidgets = [];

    for (final barcode in barcodes) {
      labelWidgets.add(_buildBarcodeLabel(
        productName: productName,
        barcode: barcode,
        fonts: fonts,
        pageFormat: pageFormat,
        price: price,
      ));

      // Add spacing between labels (except for last one)
      if (barcode != barcodes.last) {
        labelWidgets.add(pw.SizedBox(height: 10));
      }
    }

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: fonts['regular']!,
          bold: fonts['bold']!,
        ),
        build: (context) => pw.Column(
          children: labelWidgets,
          mainAxisSize: pw.MainAxisSize.min,
        ),
      ),
    );

    return doc.save();
  }

  /// Build a single barcode label widget
  static pw.Widget _buildBarcodeLabel({
    required String productName,
    required String barcode,
    required Map<String, pw.Font> fonts,
    required PdfPageFormat pageFormat,
    double? price,
  }) {
    final barcodeType =
        barcode_service.BarcodeService.detectBarcodeType(barcode);

    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          // Product name (Top)
          pw.Text(
            productName,
            style: pw.TextStyle(
              font: fonts['bold']!,
              fontSize: 12,
            ),
            textAlign: pw.TextAlign.center,
            maxLines: 2,
            overflow: pw.TextOverflow.clip,
          ),
          // pw.SizedBox(height: 15),

          // Barcode image (Middle)
          pw.Container(
            alignment: pw.Alignment.center,
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.BarcodeWidget(
                  barcode: _getPdfBarcodeType(barcodeType),
                  data: barcode,
                  width:
                      (pageFormat.width - 16) * 0.9, // 90% of available width
                  height: 50,
                  drawText:
                      false, // Disable automatic text rendering with spaces
                ),
                pw.SizedBox(height: 4),
                // Manually render barcode number without spaces
                pw.Text(
                  barcode,
                  style: pw.TextStyle(
                    font: fonts['regular']!,
                    fontSize: 10,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ],
            ),
          ),
          // pw.SizedBox(height: 10),

          // Price (Bottom)
          if (price != null)
            pw.Text(
              CurrencyManager.formatter.format(price),
              style: pw.TextStyle(
                font: fonts['bold']!,
                fontSize: 14,
              ),
              textAlign: pw.TextAlign.center,
              textDirection: pw.TextDirection.rtl,
            ),
        ],
      ),
    );
  }

  /// Convert BarcodeType enum to barcode package Barcode type
  static Barcode _getPdfBarcodeType(barcode_service.BarcodeType type) {
    switch (type) {
      case barcode_service.BarcodeType.ean13:
        return Barcode.ean13();
      case barcode_service.BarcodeType.ean8:
        return Barcode.ean8();
      case barcode_service.BarcodeType.code39:
        return Barcode.code39();
      case barcode_service.BarcodeType.code128:
        return Barcode.code128();
    }
  }

  /// Load required fonts from Google Fonts
  static Future<Map<String, pw.Font>> _loadFonts() async {
    try {
      // Load Google Fonts directly (no asset bundle)
      final arabicRegular =
          await pdf_fonts.PdfGoogleFonts.notoNaskhArabicRegular();
      final arabicBold = await pdf_fonts.PdfGoogleFonts.notoNaskhArabicBold();
      final robotoRegular = await pdf_fonts.PdfGoogleFonts.robotoRegular();
      final robotoBold = await pdf_fonts.PdfGoogleFonts.robotoBold();

      return {
        'regular': arabicRegular,
        'bold': arabicBold,
        'robotoRegular': robotoRegular,
        'robotoBold': robotoBold,
      };
    } catch (e) {
      // Error loading fonts - will throw exception below
      throw Exception('Failed to load fonts: $e');
    }
  }

  /// Generate and open print dialog for barcode PDF
  static Future<void> generateAndPrintBarcodePdf({
    required String productName,
    required List<String> barcodes,
    double? price,
  }) async {
    try {
      final pdfBytes = await generateBarcodePdfBytes(
        productName: productName,
        barcodes: barcodes,
        price: price,
      );

      // Open print dialog using Printing package
      await Printing.layoutPdf(
        onLayout: (_) async => pdfBytes,
      );
    } catch (e, s) {
      print(s);
      rethrow;
    }
  }
}
