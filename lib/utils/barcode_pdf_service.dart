import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:barcode/barcode.dart';
import 'package:printing/printing.dart';
import 'package:printing/src/fonts/gfonts.dart' as pdf_fonts;
import 'package:mahaly/services/barcode_service.dart' as barcode_service;
import 'package:mahaly/utils/user_manager.dart';

class BarcodePdfService {
  /// Generate PDF bytes for barcode labels optimized for thermal printer (80mm width)
  static Future<Uint8List> generateBarcodePdfBytes({
    required String productName,
    required List<String> barcodes,
  }) async {
    final fonts = await _loadFonts();
    final doc = pw.Document();
    
    // 80mm width for thermal printer (Rongta RP400H)
    // Height will be calculated based on content
    final pageFormat = PdfPageFormat(
      80 * PdfPageFormat.mm,
      0, // Height will be auto-calculated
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
      ));
      
      // Add spacing between labels (except for last one)
      if (barcode != barcodes.last) {
        labelWidgets.add(pw.SizedBox(height: 10));
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: fonts['regular']!,
          bold: fonts['bold']!,
        ),
        build: (context) => labelWidgets,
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
  }) {
    final barcodeType = barcode_service.BarcodeService.detectBarcodeType(barcode);
    
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          // Store name (if available)
          if ((UserManager.store?.storeName ?? '').isNotEmpty)
            pw.Text(
              UserManager.store!.storeName,
              style: pw.TextStyle(
                font: fonts['bold']!,
                fontSize: 10,
              ),
              textAlign: pw.TextAlign.center,
            ),
          if ((UserManager.store?.storeName ?? '').isNotEmpty)
            pw.SizedBox(height: 4),
          
          // Product name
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
          pw.SizedBox(height: 8),
          
          // Barcode image
          pw.Container(
            alignment: pw.Alignment.center,
            child: pw.BarcodeWidget(
              barcode: _getPdfBarcodeType(barcodeType),
              data: barcode,
              width: (pageFormat.width - 16) * 0.9, // 90% of available width
              height: 60,
              drawText: true,
              textStyle: pw.TextStyle(
                font: fonts['regular']!,
                fontSize: 10,
              ),
            ),
          ),
          pw.SizedBox(height: 4),
          
          // Barcode number text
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
  }) async {
    try {
      final pdfBytes = await generateBarcodePdfBytes(
        productName: productName,
        barcodes: barcodes,
      );
      
      // Open print dialog using Printing package
      await Printing.layoutPdf(
        onLayout: (_) async => pdfBytes,
      );
    } catch (e) {
      throw Exception('Failed to generate barcode PDF: $e');
    }
  }
}

