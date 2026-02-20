import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:printing/printing.dart';
import 'package:printing/src/fonts/gfonts.dart' as pdf_fonts;

import 'platform_specific/file_saver.dart';

class OrderShareUtil {
  static Future<Uint8List> generateOrderPdfBytes(OrderModel order) async {
    final pdf = pw.Document();
    final fonts = await _loadFonts();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: fonts['regular']!,
          bold: fonts['bold']!,
        ),
        footer: (pw.Context context) => _buildCurrencyFooter(fonts),
        build: (pw.Context context) {
          return [
            _buildHeader(fonts),
            _buildOrderInfo(order, fonts),
            _buildProductsTable(order, fonts),
            _buildOrderSummary(order, fonts),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static Future<void> generateAndShareOrderPDF(OrderModel order) async {
    final Uint8List pdfBytes = await generateOrderPdfBytes(order);
    final String fileName = 'Order-${order.id}.pdf';

    if (kIsWeb) {
      await saveFile(pdfBytes, fileName);
    } else {
      final File savedFile = await saveFile(pdfBytes, fileName) as File;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(savedFile.path)],
          text: 'orderDetailTitle'.tr(args: [order.id.toString()]),
        ),
      );
    }
  }

  static Future<void> printOrder(OrderModel order) async {
    final Uint8List pdfBytes = await generateOrderPdfBytes(order);
    await Printing.layoutPdf(onLayout: (_) async => pdfBytes);
  }

  static Future<void> printSmallOrder(OrderModel order) async {
    final fonts = await _loadFonts();
    final doc = pw.Document();
    // 80mm × 100mm ticket size
    final pageFormat = PdfPageFormat(
      80 * PdfPageFormat.mm,
      100 * PdfPageFormat.mm,
      marginAll: 4 * PdfPageFormat.mm,
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: fonts['regular']!,
          bold: fonts['bold']!,
        ),
        build: (context) => [
          // Store name and title
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              if ((UserManager.store?.storeName ?? '').isNotEmpty)
                pw.Text(
                  UserManager.store!.storeName,
                  style: pw.TextStyle(font: fonts['bold']!, fontSize: 12),
                ),
              pw.Text('order'.tr(),
                  style: pw.TextStyle(font: fonts['bold']!, fontSize: 10)),
              pw.SizedBox(height: 6),
            ],
          ),
          // Info rows
          pw.Column(
            children: [
              _miniRow('orderDateLabel'.tr(),
                  DateFormat('yyyy-MM-dd').format(order.date), fonts),
              _miniRow('customerLabel'.tr(), order.name ?? '-', fonts),
            ],
          ),
          pw.SizedBox(height: 6),
          // Items list
          pw.Column(
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    child: pw.Text('productNameHeader'.tr(),
                        style: pw.TextStyle(font: fonts['bold']!, fontSize: 9)),
                  ),
                  pw.SizedBox(width: 6),
                  pw.Text('quantity'.tr(),
                      style: pw.TextStyle(font: fonts['bold']!, fontSize: 9)),
                  pw.SizedBox(width: 6),
                  pw.Text('price'.tr(),
                      style: pw.TextStyle(font: fonts['bold']!, fontSize: 9)),
                  pw.SizedBox(width: 6),
                  pw.Text('total'.tr(),
                      style: pw.TextStyle(font: fonts['bold']!, fontSize: 9)),
                ],
              ),
              pw.Divider(),
              ...(order.products ?? []).map((p) => pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 2),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: buildMixedText(
                            p.name,
                            fonts,
                            fontSize: 8,
                            maxLines: 2,
                            overflow: pw.TextOverflow.clip,
                          ),
                        ),
                        pw.SizedBox(width: 6),
                        buildMixedText(p.quantity.toString(), fonts,
                            fontSize: 8, textAlign: pw.TextAlign.center),
                        pw.SizedBox(width: 6),
                        buildMixedText(heNumberFormatter.format(p.price), fonts,
                            fontSize: 8, textAlign: pw.TextAlign.center),
                        pw.SizedBox(width: 6),
                        buildMixedText(
                            heNumberFormatter.format(p.price * p.quantity),
                            fonts,
                            fontSize: 8,
                            textAlign: pw.TextAlign.center),
                      ],
                    ),
                  )),
            ],
          ),
          pw.Divider(),
          // Summary
          pw.Column(children: [
            _miniRow(
                'subtotal'.tr(),
                heNumberFormatter
                    .format(order.totalPrice + (order.totalDiscount ?? 0)),
                fonts,
                isBold: false),
            if ((order.totalDiscount ?? 0) > 0)
              _miniRow(
                  'discount'.tr(),
                  '- ${heNumberFormatter.format(order.totalDiscount ?? 0)}',
                  fonts),
            _miniRow('netTotal'.tr(),
                heNumberFormatter.format(order.totalPrice), fonts,
                isBold: true),
            if (order.unpaidAmount > 0)
              _miniRow('remaining'.tr(args: ['']),
                  heNumberFormatter.format(order.unpaidAmount), fonts,
                  isBold: true),
          ]),
          pw.SizedBox(height: 6),
          // Currency note
          _buildCurrencyFooter(fonts),
        ],
      ),
    );
    final bytes = await doc.save();
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  static pw.Widget _miniRow(
      String label, String value, Map<String, pw.Font> fonts,
      {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(
                  font: isBold ? fonts['bold']! : fonts['regular']!,
                  fontSize: 9)),
          buildMixedText(value, fonts, fontSize: 9),
        ],
      ),
    );
  }

  /// Loads required fonts from assets.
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
      print('Error loading fonts: $e');
      throw Exception('Failed to load fonts');
    }
  }

  /// Build text with appropriate font based on content
  static pw.Widget buildMixedText(
    String text,
    Map<String, pw.Font> fonts, {
    bool isBold = false,
    double fontSize = 12,
    PdfColor color = PdfColors.black,
    pw.TextAlign textAlign = pw.TextAlign.right,
    int? maxLines,
    pw.TextOverflow? overflow,
  }) {
    bool isNumeric = RegExp(r'^[\d,.٫٬]+$').hasMatch(text);

    return pw.Text(
      text,
      style: pw.TextStyle(
        font: isNumeric
            ? (isBold ? fonts['robotoBold']! : fonts['robotoRegular']!)
            : (isBold ? fonts['bold']! : fonts['regular']!),
        fontSize: fontSize,
        color: color,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  static pw.Widget _buildHeader(Map<String, pw.Font> fonts) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          if ((UserManager.store?.storeName ?? '').isNotEmpty)
            pw.Text(
              UserManager.store!.storeName,
              style: pw.TextStyle(
                font: fonts['bold']!,
                fontSize: 20,
              ),
            ),
          if ((UserManager.store?.storeName ?? '').isNotEmpty)
            pw.SizedBox(height: 5),
          pw.SizedBox(height: 5),
          pw.Text(
            'order'.tr(),
            style: pw.TextStyle(
              font: fonts['bold']!,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildOrderInfo(
      OrderModel order, Map<String, pw.Font> fonts) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 10),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(width: 1, color: PdfColors.grey300),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
            'orderDateLabel'.tr(),
            DateFormat('yyyy-MM-dd').format(order.date),
            fonts,
          ),
          _buildInfoRow('customerLabel'.tr(), order.name ?? '-', fonts),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoRow(
      String label, String value, Map<String, pw.Font> fonts) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              font: fonts['bold']!,
              fontSize: 12,
            ),
          ),
          buildMixedText(
            value,
            fonts,
            fontSize: 12,
            textAlign: pw.TextAlign.left,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildProductsTable(
      OrderModel order, Map<String, pw.Font> fonts) {
    final headers = [
      'total'.tr(),
      'price'.tr(),
      'quantity'.tr(),
      'productNameHeader'.tr(),
    ];

    final data = order.products?.map((product) {
          return [
            heNumberFormatter.format(product.price * product.quantity),
            heNumberFormatter.format(product.price),
            product.quantity.toString(),
            product.name,
          ];
        }).toList() ??
        [];

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 15),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'products'.tr(),
            style: pw.TextStyle(
              font: fonts['bold']!,
              fontSize: 16,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: headers.map((header) {
                  return pw.Container(
                    alignment: pw.Alignment.center,
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(
                      header,
                      style: pw.TextStyle(
                        font: fonts['bold']!,
                      ),
                    ),
                  );
                }).toList(),
              ),
              ...data.map(
                (row) => pw.TableRow(
                  children: row.map((cell) {
                    return pw.Container(
                      alignment: pw.Alignment.center,
                      padding: const pw.EdgeInsets.all(5),
                      child: buildMixedText(
                        cell,
                        fonts,
                        textAlign: pw.TextAlign.center,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildOrderSummary(
      OrderModel order, Map<String, pw.Font> fonts) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 10),
      child: pw.Column(
        children: [
          _buildSummaryRow(
            'subtotal'.tr(),
            heNumberFormatter.format(
              order.totalPrice + (order.totalDiscount ?? 0),
            ),
            fonts,
          ),
          if ((order.totalDiscount ?? 0) > 0)
            _buildSummaryRow(
              'discount'.tr(),
              '- ${heNumberFormatter.format(order.totalDiscount ?? 0)}',
              fonts,
            ),
          pw.Divider(color: PdfColors.grey300),
          _buildSummaryRow(
            'netTotal'.tr(),
            heNumberFormatter.format(order.totalPrice),
            fonts,
            isBold: true,
          ),
          if (order.unpaidAmount > 0)
            _buildSummaryRow(
              'remaining'.tr(args: ['']),
              heNumberFormatter.format(order.unpaidAmount),
              fonts,
              isBold: true,
              color: PdfColors.red,
            ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryRow(
    String label,
    String value,
    Map<String, pw.Font> fonts, {
    bool isBold = false,
    PdfColor color = PdfColors.black,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              font: isBold ? fonts['bold']! : fonts['regular']!,
            ),
          ),
          buildMixedText(
            value,
            fonts,
            isBold: isBold,
            color: color,
          ),
        ],
      ),
    );
  }

  static Future<void> shareOrder(OrderModel order) async {
    try {
      await generateAndShareOrderPDF(order);
    } catch (e) {
      print('Error sharing order: $e');
    }
  }

  static String _activeCurrencyKey() {
    switch (CurrencyManager.activeCurrency) {
      case AppCurrency.usd:
        return 'currencyUSD';
      case AppCurrency.jod:
        return 'currencyJOD';
      case AppCurrency.nis:
        return 'currencyNIS';
    }
  }

  static pw.Widget _buildCurrencyFooter(Map<String, pw.Font> fonts) {
    final String currencyNote =
        '${'currency'.tr()}: ${_activeCurrencyKey().tr()}';
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        currencyNote,
        style: pw.TextStyle(
          font: fonts['regular']!,
          fontSize: 10,
          color: PdfColors.grey700,
        ),
      ),
    );
  }
}
