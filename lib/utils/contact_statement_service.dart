import 'dart:io'; // Needed for File, Directory
import 'dart:typed_data'; // Needed for Uint8List
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/models/customer_statement/customer_statement_response.dart';
import 'package:mahaly/models/customer_statement/statement_summary.dart';
import 'package:mahaly/models/customer_statement/transaction_models.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'dart:ui' show Color;

// Import the platform-specific saver implementation
import 'platform_specific/file_saver.dart';

class ContactStatementService {
  /// Fetches contact statement data from API with optional date range filtering.
  static Future<CustomerStatementResponse> fetchContactStatement(
      dynamic contactId,
      {DateTime? startDate,
      DateTime? endDate}) async {
    try {
      // Build query parameters for date filtering
      Map<String, dynamic> queryParams = {};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
      }
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String().split('T')[0];
      }

      final response = await ApiClient.get(
        '/api/v1/contacts/$contactId/statement',
        isAuth: true,
        query: queryParams,
      );
      return CustomerStatementResponse.fromJson(response.data);
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      throw Exception('Failed to fetch contact statement: ${e.toString()}');
    }
  }

  /// Generates the PDF statement file for a contact and returns the File object.
  static Future<File> generatePdfStatement(dynamic contactId,
      {DateTime? startDate, DateTime? endDate}) async {
    try {
      final statement = await fetchContactStatement(contactId,
          startDate: startDate, endDate: endDate);
      final pdfFile = await _generatePdf(statement);
      return pdfFile;
    } catch (e) {
      debugPrint('Error generating PDF statement: ${e.toString()}');
      throw Exception('فشل في إنشاء كشف الحساب PDF: ${e.toString()}');
    }
  }

  /// Generates the Excel statement file for a contact and returns the File object.
  static Future<File> generateExcelStatement(dynamic contactId,
      {DateTime? startDate, DateTime? endDate}) async {
    try {
      final statement = await fetchContactStatement(contactId,
          startDate: startDate, endDate: endDate);
      // _generateExcel now handles saving via saveFile and returns the File object
      final excelFile = await _generateExcel(statement);
      return excelFile;
    } catch (e) {
      debugPrint('Error generating Excel statement: ${e.toString()}');
      throw Exception('فشل في إنشاء كشف الحساب Excel: ${e.toString()}');
    }
  }

  // --- PDF Generation Logic (Existing - Requires dart:io) ---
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

    // Save the PDF (uses dart:io)
    final output = await getTemporaryDirectory();
    final sanitizedFileName = 'كشف_حساب_${statement.customer.name}.pdf'
        .replaceAll(RegExp(r'[\\/*?:"<>|]'), '_');
    final file = File('${output.path}/$sanitizedFileName');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  // --- PDF Helper Methods ---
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

  static String _getStatementDateRange(List<TransactionBase> transactions) {
    if (transactions.isEmpty) return '';

    // Sort transactions by date
    final sortedTransactions = List<TransactionBase>.from(transactions)
      ..sort((a, b) => a.date.compareTo(b.date));

    final firstDate = dateFormatter.format(sortedTransactions.first.date);
    final lastDate = dateFormatter.format(sortedTransactions.last.date);

    return 'الفترة: $firstDate - $lastDate';
  }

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
              // _buildSummaryItem('مجموع المشتريات', summary.totalOrders, font),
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

  // --- Excel Generation Logic (Refactored) ---
  static Future<File> _generateExcel(
      CustomerStatementResponse statement) async {
    // 1. Initialize Workbook and Sheet (Same as before)
    final xlsio.Workbook workbook = xlsio.Workbook();
    final xlsio.Worksheet sheet = workbook.worksheets[0];
    sheet.name = 'Statement';
    sheet.isRightToLeft = true;

    // 2. Define Styles (Same as before)
    final xlsio.Style headerStyle = workbook.styles.add('HeaderStyle');
    headerStyle.bold = true;
    headerStyle.hAlign = xlsio.HAlignType.right;
    headerStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style dataStyle = workbook.styles.add('DataStyle');
    dataStyle.hAlign = xlsio.HAlignType.right;
    dataStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style numberStyle = workbook.styles.add('NumberStyle');
    numberStyle.numberFormat = '#,##0.000';
    numberStyle.hAlign = xlsio.HAlignType.right;
    numberStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style evenRowStyle = workbook.styles.add('EvenRowStyle');
    evenRowStyle.backColorRgb =
        Color.fromARGB(255, 242, 242, 242); // Light grey
    evenRowStyle.hAlign = xlsio.HAlignType.right;
    evenRowStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style oddRowStyle = workbook.styles.add('OddRowStyle');
    oddRowStyle.backColorRgb = Color.fromARGB(255, 255, 255, 255); // White
    oddRowStyle.hAlign = xlsio.HAlignType.right;
    oddRowStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style totalStyle = workbook.styles.add('TotalStyle');
    totalStyle.bold = true;
    totalStyle.numberFormat = '#,##0.000';
    totalStyle.hAlign = xlsio.HAlignType.right;
    totalStyle.vAlign = xlsio.VAlignType.center;
    totalStyle.backColorRgb =
        Color.fromARGB(255, 217, 217, 217); // Example grey background

    // 3. Write Headers (Same as before)
    final headers = [
      '#',
      'تاريخ السند',
      'رقم السند',
      'نوع السند',
      'سعر الصرف',
      'عملة السند',
      'مدين',
      'دائن',
      'الرصيد',
      'ملاحظات'
    ];
    final xlsio.Range headerRange = sheet.getRangeByIndex(1, 1, 1, 10);
    headerRange.cellStyle = headerStyle;
    for (int i = 0; i < headers.length; i++) {
      sheet.getRangeByIndex(1, i + 1).setText(headers[i]);
    }

    // 4. Write Previous Balance Row (Same as before)
    int currentRow = 2;
    sheet.getRangeByIndex(currentRow, 4).setText('الرصيد السابق');
    sheet
        .getRangeByIndex(currentRow, 9)
        .setNumber(statement.summary.initialBalance.toDouble());
    sheet.getRangeByIndex(currentRow, 9).cellStyle = numberStyle;
    sheet.getRangeByIndex(currentRow, 1, currentRow, 10).cellStyle =
        oddRowStyle;
    // Ensure number format is reapplied over row style
    sheet.getRangeByIndex(currentRow, 9).cellStyle.numberFormat =
        numberStyle.numberFormat;

    // 5. Iterate and Write Transactions (Same as before)
    double currentBalance = statement.summary.initialBalance.toDouble();
    double totalDebit = 0.0;
    double totalCredit = 0.0;
    int entryNumber = 1;

    final sortedTransactions =
        List<TransactionBase>.from(statement.transactions)
          ..sort((a, b) => a.date.compareTo(b.date));

    for (final transaction in sortedTransactions) {
      currentRow++;
      double debitAmount = 0.0;
      double creditAmount = 0.0;
      String transactionType = '';

      if (transaction.type == 'order') {
        transactionType = 'فاتورة مبيعات';
      } else if (transaction.type == 'purchase') {
        transactionType = 'فاتورة مشتريات';
      } else if (transaction.type == 'payment') {
        transactionType = 'سند القبض';
      } else if (transaction.type == 'check') {
        transactionType = 'شيك';
      }

      if (transaction.balanceEffect < 0) {
        creditAmount = transaction.balanceEffect.abs();
      } else {
        debitAmount = transaction.balanceEffect.abs();
      }

      currentBalance = currentBalance + transaction.balanceEffect;
      totalDebit += debitAmount;
      totalCredit += creditAmount;

      sheet.getRangeByIndex(currentRow, 1).setNumber(entryNumber.toDouble());
      sheet
          .getRangeByIndex(currentRow, 2)
          .setText(dateFormatter.format(transaction.date));
      sheet.getRangeByIndex(currentRow, 3).setText(transaction.reference);
      sheet.getRangeByIndex(currentRow, 4).setText(transactionType);
      sheet.getRangeByIndex(currentRow, 5).setNumber(1.0);
      sheet.getRangeByIndex(currentRow, 6).setText('شيقل');
      if (debitAmount > 0) {
        sheet.getRangeByIndex(currentRow, 7).setNumber(debitAmount);
      }
      if (creditAmount > 0) {
        sheet.getRangeByIndex(currentRow, 8).setNumber(creditAmount);
      }
      sheet.getRangeByIndex(currentRow, 9).setNumber(currentBalance);
      sheet.getRangeByIndex(currentRow, 10).setText(transaction.notes);

      sheet.getRangeByIndex(currentRow, 7).cellStyle = numberStyle;
      sheet.getRangeByIndex(currentRow, 8).cellStyle = numberStyle;
      sheet.getRangeByIndex(currentRow, 9).cellStyle = numberStyle;

      final xlsio.Style rowStyle =
          (currentRow % 2 == 0) ? evenRowStyle : oddRowStyle;
      sheet.getRangeByIndex(currentRow, 1, currentRow, 10).cellStyle = rowStyle;

      sheet.getRangeByIndex(currentRow, 7).cellStyle.numberFormat =
          numberStyle.numberFormat;
      sheet.getRangeByIndex(currentRow, 8).cellStyle.numberFormat =
          numberStyle.numberFormat;
      sheet.getRangeByIndex(currentRow, 9).cellStyle.numberFormat =
          numberStyle.numberFormat;

      entryNumber++;
    }

    // 6. Write Totals Row (Same as before)
    currentRow++;
    sheet.getRangeByIndex(currentRow, 10).setText('المجموع');
    sheet.getRangeByIndex(currentRow, 10).cellStyle = totalStyle;
    sheet.getRangeByIndex(currentRow, 9).setNumber(currentBalance);
    sheet.getRangeByIndex(currentRow, 9).cellStyle = totalStyle;
    sheet.getRangeByIndex(currentRow, 7).setNumber(totalDebit);
    sheet.getRangeByIndex(currentRow, 7).cellStyle = totalStyle;
    sheet.getRangeByIndex(currentRow, 8).setNumber(totalCredit);
    sheet.getRangeByIndex(currentRow, 8).cellStyle = totalStyle;

    // 7. Save Workbook to Bytes (Same as before)
    final List<int> bytes = workbook.saveAsStream();
    workbook.dispose();

    // 8. Save using platform-specific saver
    final String fileName = 'كشف_حساب_${statement.customer.name}.xlsx';
    // saveFile handles web download or saving to temp dir based on platform
    await saveFile(Uint8List.fromList(bytes), fileName);

    // 9. Return a File object pointing to the expected location (uses dart:io)
    // This maintains the function signature, even though on web the actual
    // file is handled by browser download via saveFile.
    final sanitizedFileName = fileName.replaceAll(RegExp(r'[\\/*?:"<>|]'), '_');
    final outputDir = await getTemporaryDirectory()
        .catchError((_) => Directory('')); // Use dart:io Directory
    final filePath = '${outputDir.path}/$sanitizedFileName';
    return File(filePath); // Use dart:io File
  }
}
