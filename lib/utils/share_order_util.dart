import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class OrderShareUtil {
  static Future<File> generateOrderPDF(OrderModel order) async {
    // Create a PDF document
    final pdf = pw.Document();

    // Load fonts for Arabic text and numeric content
    final fonts = await _loadFonts();

    // Add pages to the PDF document
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: fonts['regular']!,
          bold: fonts['bold']!,
        ),
        build: (pw.Context context) {
          return [
            // Header with company info
            _buildHeader(fonts),

            // Order info section
            _buildOrderInfo(order, fonts),

            // Products table
            _buildProductsTable(order, fonts),

            // Order summary
            _buildOrderSummary(order, fonts),

            // Footer
            _buildFooter(fonts),
          ];
        },
      ),
    );

    // Save the PDF file
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/Order-${order.id}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  /// Loads required fonts from assets.
  static Future<Map<String, pw.Font>> _loadFonts() async {
    try {
      final arabicRegularData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
      final arabicBoldData = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
      final latinRegularData = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
      final latinBoldData = await rootBundle.load('assets/fonts/Roboto-Bold.ttf');

      return {
        'regular': pw.Font.ttf(arabicRegularData),
        'bold': pw.Font.ttf(arabicBoldData),
        'robotoRegular': pw.Font.ttf(latinRegularData),
        'robotoBold': pw.Font.ttf(latinBoldData),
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
      }) {
    // Check if text is mostly numeric (contains digits, periods, commas)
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
    );
  }

  static pw.Widget _buildHeader(Map<String, pw.Font> fonts) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.SizedBox(height: 5),
          pw.Text(
            'فاتورة مبيعات',
            style: pw.TextStyle(
              font: fonts['bold']!,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildOrderInfo(OrderModel order, Map<String, pw.Font> fonts) {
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
            'التاريخ:',
            DateFormat('yyyy-MM-dd').format(order.date),
            fonts,
          ),
          _buildInfoRow('الزبون:', order.customerName ?? 'غير معروف', fonts),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoRow(String label, String value, Map<String, pw.Font> fonts) {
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

  static pw.Widget _buildProductsTable(OrderModel order, Map<String, pw.Font> fonts) {
    final headers = [
      'الصنف',
      'الكمية',
      'السعر',
      'المجموع',
    ];

    final data = order.products?.map((product) {
      return [
        product.name,
        product.quantity.toString(),
        numberFormatterWithText.format(product.price),
        numberFormatterWithText.format(product.price * product.quantity),
      ];
    }).toList() ??
        [];

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 15),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'المنتجات',
            style: pw.TextStyle(
              font: fonts['bold']!,
              fontSize: 16,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              // Table header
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
              // Table data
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

  static pw.Widget _buildOrderSummary(OrderModel order, Map<String, pw.Font> fonts) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 10),
      child: pw.Column(
        children: [
          _buildSummaryRow(
            'المجموع المنتجات:',
            numberFormatterWithText.format(
              order.totalPrice + (order.totalDiscount ?? 0),
            ),
            fonts,
          ),
          if ((order.totalDiscount ?? 0) > 0)
            _buildSummaryRow(
              'الخصم:',
              '- ${numberFormatterWithText.format(order.totalDiscount)}',
              fonts,
            ),
          pw.Divider(color: PdfColors.grey300),
          _buildSummaryRow(
            'المجموع النهائي:',
            numberFormatterWithText.format(order.totalPrice),
            fonts,
            isBold: true,
          ),
          if (order.unpaidAmount > 0)
            _buildSummaryRow(
              'المبلغ المتبقي:',
              numberFormatterWithText.format(order.unpaidAmount),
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

  static pw.Widget _buildFooter(Map<String, pw.Font> fonts) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 20),
      alignment: pw.Alignment.center,
      child: pw.Text(
        'شكراً لتعاملكم معنا',
        style: pw.TextStyle(
          font: fonts['regular']!,
          fontSize: 14,
        ),
      ),
    );
  }

  static Future<void> shareOrder(OrderModel order) async {
    try {
      final file = await generateOrderPDF(order);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'فاتورة طلب #${order.id}',
        subject: 'فاتورة طلب #${order.id}',
      );
    } catch (e, s) {
      print('Error sharing order: $e');
      print('Error sharing order: $s');
    }
  }
}