import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/models/customer_statement/statement_summary.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:mahaly/models/customer_statement/customer_statement_response.dart';
import 'package:mahaly/models/customer_statement/transaction_models.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';

class ContactStatementService {
  /// Fetches contact statement data from API.
  static Future<CustomerStatementResponse> fetchContactStatement(
      int contactId) async {
    try {
      final response = await ApiClient.get(
        '/api/v1/contacts/$contactId/statement',
        isAuth: true,
      );
      return CustomerStatementResponse.fromJson(response.data);
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      throw Exception('Failed to fetch contact statement: ${e.toString()}');
    }
  }

  /// Generates and shares the PDF statement for a contact.
  static Future<void> generateAndShareStatement(dynamic contactId) async {
    try {
      final statement = await fetchContactStatement(contactId);
      final pdfFile = await _generatePdf(statement);
      await Share.shareXFiles(
        [XFile(pdfFile.path)],
        text: 'كشف حساب جهة الاتصال ${statement.customer.name}',
        subject: 'كشف حساب جهة الاتصال ${statement.customer.name}',
      );
    } catch (e) {
      debugPrint('Error generating statement: ${e.toString()}');
      throw Exception('فشل في إنشاء كشف الحساب: ${e.toString()}');
    }
  }

  /// Loads required fonts from assets.
  static Future<Map<String, pw.Font>> _loadFonts() async {
    try {
      final arabicRegularData =
          await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
      final arabicBoldData =
          await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
      final latinRegularData =
          await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
      final latinBoldData =
          await rootBundle.load('assets/fonts/Roboto-Bold.ttf');

      return {
        'regular': pw.Font.ttf(arabicRegularData),
        'bold': pw.Font.ttf(arabicBoldData),
        'robotoRegular': pw.Font.ttf(latinRegularData),
        'robotoBold': pw.Font.ttf(latinBoldData),
      };
    } catch (e) {
      debugPrint('Error loading fonts: $e');
      throw Exception('Failed to load fonts');
    }
  }

  /// Create text style with appropriate font for mixed Arabic/numeric content
  static pw.TextStyle createMixedTextStyle({
    required Map<String, pw.Font> fonts,
    bool isBold = false,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
  }) {
    return pw.TextStyle(
      font: isBold ? fonts['bold']! : fonts['regular']!,
      fontSize: fontSize,
      color: color,
    );
  }

  /// Create text style specifically for numeric content
  static pw.TextStyle createNumericTextStyle({
    required Map<String, pw.Font> fonts,
    bool isBold = false,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
  }) {
    return pw.TextStyle(
      font: isBold ? fonts['robotoBold']! : fonts['robotoRegular']!,
      fontSize: fontSize,
      color: color,
    );
  }

  /// Build text with appropriate font based on content
  static pw.Widget buildMixedText(
    String text,
    Map<String, pw.Font> fonts, {
    bool isBold = false,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
    pw.TextAlign textAlign = pw.TextAlign.right,
  }) {
    // Check if text is mostly numeric (contains digits, periods, commas)
    bool isNumeric = RegExp(r'^[\d,.٫٬]+$').hasMatch(text);

    return pw.Text(
      text,
      style: isNumeric
          ? createNumericTextStyle(
              fonts: fonts, isBold: isBold, fontSize: fontSize, color: color)
          : createMixedTextStyle(
              fonts: fonts, isBold: isBold, fontSize: fontSize, color: color),
      textAlign: textAlign,
    );
  }

  /// Generates the PDF document from the statement data with improved layout.
  static Future<File> _generatePdf(CustomerStatementResponse statement) async {
    final fonts = await _loadFonts();
    final pdf = pw.Document();
    final dateRangeText = _getStatementDateRange(statement.transactions);

    // Use a single MultiPage approach for consistent pagination
    pdf.addPage(
      pw.MultiPage(
        maxPages: 100,
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: fonts['regular'],
          bold: fonts['bold'],
        ),
        header: (context) => _buildHeader(context, statement, fonts['regular']!,
            fonts['bold']!, dateRangeText),
        footer: (context) => _buildFooter(context, fonts['regular']!),
        build: (context) {
          final List<pw.Widget> content = [];

          // Add contact info and summary
          content.add(
              _buildContactInfo(statement, fonts['regular']!, fonts['bold']!));
          content.add(pw.SizedBox(height: 20));
          content.add(_buildSummary(
              statement.summary, fonts['regular']!, fonts['bold']!));
          content.add(pw.SizedBox(height: 20));

          // Add transactions section title
          content.add(
            pw.Header(
              level: 1,
              child: pw.Text(
                'العمليات',
                style: pw.TextStyle(font: fonts['bold']!, fontSize: 18),
              ),
            ),
          );

          // Add transactions table
          content.add(_buildTransactionsTable(statement.transactions, fonts));

          return content;
        },
      ),
    );

    // Save the PDF
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/كشف_حساب_${statement.customer.name}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  /// Get date range text for the statement period
  static String _getStatementDateRange(List<TransactionBase> transactions) {
    if (transactions.isEmpty) return '';

    // Sort transactions by date
    final sortedTransactions = List<TransactionBase>.from(transactions)
      ..sort((a, b) => a.date.compareTo(b.date));

    final firstDate = dateFormatter.format(sortedTransactions.first.date);
    final lastDate = dateFormatter.format(sortedTransactions.last.date);

    return 'الفترة: $firstDate - $lastDate';
  }

  /// Build transactions table with improved formatting
  static pw.Widget _buildTransactionsTable(
      List<TransactionBase> transactions, Map<String, pw.Font> fonts) {
    final tableHeaders = [
      _buildTableCell('التاريخ',
          isHeader: true, font: fonts['bold']!, fonts: fonts),
      _buildTableCell('التفاصيل',
          isHeader: true, font: fonts['bold']!, fonts: fonts),
      _buildTableCell('النوع',
          isHeader: true, font: fonts['bold']!, fonts: fonts),
      _buildTableCell('المبلغ/التأثير',
          isHeader: true, font: fonts['bold']!, fonts: fonts),
      _buildTableCell('المديونية',
          isHeader: true, font: fonts['bold']!, fonts: fonts),
    ];

    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: const pw.FixedColumnWidth(60), // Date
        1: const pw.FixedColumnWidth(80), // Reference
        2: const pw.FixedColumnWidth(50), // Type
        3: const pw.FixedColumnWidth(70), // Amount
        4: const pw.FixedColumnWidth(90), // Details
        5: const pw.FixedColumnWidth(70), // Balance
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: tableHeaders,
        ),
        ...transactions.map((transaction) {
          final String formattedDate = dateFormatter.format(transaction.date);
          final String typeText = _getTransactionTypeText(transaction.type);
          final String amountText = _getTransactionAmountText(transaction);

          return pw.TableRow(
            decoration: pw.BoxDecoration(
              color:
                  transaction.type == 'payment' || transaction.type == 'check'
                      ? PdfColors.green50
                      : PdfColors.white,
            ),
            children: [
              _buildTableCell(formattedDate,
                  font: fonts['regular']!, fonts: fonts),
              _buildTableCell(transaction.reference,
                  font: fonts['regular']!, fonts: fonts),
              _buildTableCell(typeText, font: fonts['regular']!, fonts: fonts),
              _buildTableCell(
                amountText,
                font: fonts['regular']!,
                fonts: fonts,
                textColor:
                    transaction.type == 'payment' || transaction.type == 'check'
                        ? PdfColors.green800
                        : PdfColors.black,
              ),
              _buildTableCell(
                heNumberFormatter.format(transaction.balance),
                font: fonts['regular']!,
                fonts: fonts,
                textColor: transaction.balance > 0
                    ? PdfColors.red800
                    : PdfColors.black,
              ),
            ],
          );
        }),
      ],
    );
  }

  /// Build PDF header with date range.
  static pw.Widget _buildHeader(
    pw.Context context,
    CustomerStatementResponse statement,
    pw.Font font,
    pw.Font boldFont,
    String dateRangeText,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                UserManager.store?.storeName ?? '',
                style: pw.TextStyle(font: boldFont, fontSize: 20),
              ),
              pw.Text(
                'كشف حساب جهة اتصال',
                style: pw.TextStyle(font: font, fontSize: 12),
              ),
              if (dateRangeText.isNotEmpty)
                pw.Text(
                  dateRangeText,
                  style: pw.TextStyle(font: font, fontSize: 10),
                ),
            ],
          ),
          pw.Text(
            'تاريخ الإنشاء: ${dateFormatter.format(DateTime.now())}',
            style: pw.TextStyle(font: font, fontSize: 10),
          ),
        ],
      ),
    );
  }

  /// Build PDF footer with page numbers and timestamp.
  static pw.Widget _buildFooter(pw.Context context, pw.Font font) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'تم إنشائه بواسطة تطبيق محلي',
            style: pw.TextStyle(font: font, fontSize: 8),
          ),
          pw.Text(
            'صفحة ${context.pageNumber} من ${context.pagesCount}',
            style: pw.TextStyle(font: font, fontSize: 10),
          ),
        ],
      ),
    );
  }

  /// Build contact info section with improved layout.
  static pw.Widget _buildContactInfo(
    CustomerStatementResponse statement,
    pw.Font font,
    pw.Font boldFont,
  ) {
    final contact = statement
        .customer; // Assuming statement.customer still holds contact data
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey200,
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'معلومات جهة الاتصال',
            style: pw.TextStyle(font: boldFont, fontSize: 16),
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('الاسم: ${contact.name}',
                  style: pw.TextStyle(font: font)),
              pw.Text('رقم الهاتف: ${contact.phone}',
                  style: pw.TextStyle(font: font)),
            ],
          ),
        ],
      ),
    );
  }

  /// Build summary section with improved styling.
  static pw.Widget _buildSummary(
    StatementSummary summary,
    pw.Font font,
    pw.Font boldFont,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        borderRadius: pw.BorderRadius.circular(5),
        border: pw.Border.all(color: PdfColors.blue200),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'ملخص الحساب',
            style: pw.TextStyle(font: boldFont, fontSize: 16),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem('مجموع المشتريات', summary.totalOrders, font),
              _buildSummaryItem('مجموع المدفوعات', summary.totalPaid, font),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(
                  'المديونية الحالية', summary.currentBalance, font),
              _buildSummaryItem('الشيكات المعلقة', summary.pendingChecks, font),
            ],
          ),
          pw.Divider(color: PdfColors.blue200),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Text(
                'المديونية النهائية: ',
                style: pw.TextStyle(font: boldFont),
              ),
              pw.Text(
                numberFormatterWithText
                    .format(summary.currentBalance + summary.pendingChecks),
                style: pw.TextStyle(
                  font: boldFont,
                  color: summary.currentBalance > 0
                      ? PdfColors.red
                      : PdfColors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build individual summary item with enhanced styling.
  static pw.Widget _buildSummaryItem(String title, num value, pw.Font font) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 3, horizontal: 5),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(3),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title, style: pw.TextStyle(font: font)),
          pw.SizedBox(width: 5),
          pw.Text(
            heNumberFormatter.format(value),
            style: pw.TextStyle(
              font: font,
              color: value > 0 ? PdfColors.red : PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  /// Build table cell with text and optional color.
  static pw.Widget _buildTableCell(
    String text, {
    bool isHeader = false,
    required pw.Font font,
    PdfColor? textColor,
    required Map<String, pw.Font> fonts,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      alignment: pw.Alignment.center,
      child: buildMixedText(
        text,
        fonts,
        isBold: isHeader,
        color: textColor ?? PdfColors.black,
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  /// Get transaction type as Arabic text.
  static String _getTransactionTypeText(String type) {
    switch (type) {
      case 'order':
        return 'عملية بيع';
      case 'purchase':
        return 'عملية شراء';
      case 'payment':
        return 'دفعة نقدية';
      case 'check':
        return 'شيك';
      default:
        return type;
    }
  }

  /// Get formatted amount text based on transaction type.
  static String _getTransactionAmountText(TransactionBase transaction) {
    if (transaction is OrderTransaction) {
      return heNumberFormatter.format(transaction.balanceEffect);
    } else if (transaction is PaymentTransaction) {
      return heNumberFormatter.format(transaction.balanceEffect);
    } else if (transaction is CheckTransaction) {
      final status = transaction.status == 'pending' ? '(معلق)' : '';
      return '${heNumberFormatter.format(transaction.balanceEffect)} $status';
    }
    return heNumberFormatter.format(transaction.balanceEffect.abs());
  }
}
