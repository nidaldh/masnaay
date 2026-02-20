import 'package:flutter/material.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:mahaly/screens/cash/desktop_cash_layout.dart';
import 'package:mahaly/screens/cash/mobile_cash_layout.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:mahaly/utils/platform_specific/file_saver.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:easy_localization/easy_localization.dart';

class CashInfoScreen extends StatefulWidget {
  const CashInfoScreen({super.key});

  @override
  _CashInfoScreenState createState() => _CashInfoScreenState();
}

class _CashInfoScreenState extends State<CashInfoScreen> {
  bool isLoading = true;
  bool _isExporting = false;
  List<CashTransaction> transactions = [];
  double? totalCash = 0.0;
  double? income = 0.0;
  double? outcome = 0.0;
  String? errorMessage;
  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1);
    endDate = now;
    _fetchCashInfo();
  }

  Future<void> _fetchCashInfo() async {
    setState(() => isLoading = true);

    if (startDate == null || endDate == null) {
      setState(() {
        errorMessage = 'error_select_start_end_date'.tr();
        isLoading = false;
      });
      return;
    }

    final String formattedStartDate = dateFormatter.format(startDate!);
    final String formattedEndDate = dateFormatter.format(endDate!);

    try {
      final response = await ApiClient.get(
        '/api/v1/cash',
        query: {
          'start_date': formattedStartDate,
          'end_date': formattedEndDate,
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          transactions = (response.data['transactions'] as List)
              .map((json) => CashTransaction.fromJson(json))
              .toList();
          totalCash = double.tryParse(response.data['total_cash'].toString());
          income = double.tryParse(response.data['income'].toString());
          outcome = double.tryParse(response.data['outcome'].toString());
          errorMessage = null;
        });
      } else {
        setState(() {
          errorMessage = 'error_fetching_data'.tr();
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'error_server_connection'.tr();
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _exportToExcel() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    _showGeneratingDialog(context, 'generating_cash_report'.tr());

    try {
      final CashScreenArguments args = CashScreenArguments(
        transactions: transactions,
        totalCash: totalCash,
        income: income,
        outcome: outcome,
        startDate: startDate,
        endDate: endDate,
      );
      final File excelFile = await _generateExcelForCashScreen(args);

      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        if (!kIsWeb) {
          await _showShareDownloadOptions(
              context, excelFile, 'cash_report_title'.tr());
        } else {
          successSnackBar(context, 'cash_report_download_success'.tr());
        }
      }
    } catch (e, s) {
      debugPrint('Error exporting to Excel: ${e.toString()}');
      debugPrint(s.toString());
      if (mounted) {
        Navigator.of(context).pop();
        errorSnackBar(context,
            'cash_report_generate_fail'.tr().replaceFirst('{}', e.toString()));
      }
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<File> _generateExcelForCashScreen(CashScreenArguments args) async {
    final xlsio.Workbook workbook = xlsio.Workbook();
    final xlsio.Worksheet sheet = workbook.worksheets[0];
    sheet.name = 'cash_report_sheet_name'.tr();
    sheet.isRightToLeft = context.locale.languageCode == 'ar';

    final xlsio.Style headerStyle = workbook.styles.add('HeaderStyle');
    headerStyle.bold = true;
    headerStyle.hAlign = xlsio.HAlignType.center;
    headerStyle.vAlign = xlsio.VAlignType.center;
    headerStyle.backColorRgb = Color.fromARGB(255, 220, 220, 220);

    final xlsio.Style dataStyle = workbook.styles.add('DataStyle');
    dataStyle.hAlign = xlsio.HAlignType.right;
    dataStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style numberStyle = workbook.styles.add('NumberStyle');
    numberStyle.numberFormat = '#,##0.00';
    numberStyle.hAlign = xlsio.HAlignType.right;
    numberStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style textStyle = workbook.styles.add('TextStyle');
    textStyle.hAlign = xlsio.HAlignType.right;
    textStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style evenRowStyle = workbook.styles.add('EvenRowStyle');
    evenRowStyle.backColorRgb = Color.fromARGB(255, 242, 242, 242);
    evenRowStyle.hAlign = xlsio.HAlignType.right;
    evenRowStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style oddRowStyle = workbook.styles.add('OddRowStyle');
    oddRowStyle.backColorRgb = Color.fromARGB(255, 255, 255, 255);
    oddRowStyle.hAlign = xlsio.HAlignType.right;
    oddRowStyle.vAlign = xlsio.VAlignType.center;

    final xlsio.Style totalLabelStyle = workbook.styles.add('TotalLabelStyle');
    totalLabelStyle.bold = true;
    totalLabelStyle.hAlign = xlsio.HAlignType.right;
    totalLabelStyle.vAlign = xlsio.VAlignType.center;
    totalLabelStyle.backColorRgb = Color.fromARGB(255, 217, 217, 217);

    final xlsio.Style totalValueStyle = workbook.styles.add('TotalValueStyle');
    totalValueStyle.bold = true;
    totalValueStyle.numberFormat = '#,##0.00';
    totalValueStyle.hAlign = xlsio.HAlignType.right;
    totalValueStyle.vAlign = xlsio.VAlignType.center;
    totalValueStyle.backColorRgb = Color.fromARGB(255, 217, 217, 217);

    final headers = [
      'excel_date'.tr(),
      'excel_details'.tr(),
      'excel_amount'.tr()
    ];
    for (int i = 0; i < headers.length; i++) {
      sheet.getRangeByIndex(1, i + 1).setText(headers[i]);
      sheet.getRangeByIndex(1, i + 1).cellStyle = headerStyle;
    }
    sheet.setColumnWidthInPixels(1, 100);
    sheet.setColumnWidthInPixels(2, 250);
    sheet.setColumnWidthInPixels(3, 120);

    int currentRow = 2;
    final sortedTransactions = List<CashTransaction>.from(args.transactions)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (int i = 0; i < sortedTransactions.length; i++) {
      final transaction = sortedTransactions[i];
      final bool isEvenRow = i % 2 == 0;
      final xlsio.Style baseRowStyle = isEvenRow ? evenRowStyle : oddRowStyle;

      sheet
          .getRangeByIndex(currentRow, 1)
          .setText(dateFormatter.format(transaction.createdAt.toLocal()));
      sheet.getRangeByIndex(currentRow, 1).cellStyle = baseRowStyle;

      sheet
          .getRangeByIndex(currentRow, 2)
          .setText(buildTransactionDetail(transaction));
      sheet.getRangeByIndex(currentRow, 2).cellStyle = textStyle;
      sheet.getRangeByIndex(currentRow, 2).cellStyle.backColorRgb =
          baseRowStyle.backColorRgb;

      sheet
          .getRangeByIndex(currentRow, 3)
          .setNumber(transaction.amount.toDouble());
      sheet.getRangeByIndex(currentRow, 3).cellStyle = numberStyle;
      sheet.getRangeByIndex(currentRow, 3).cellStyle.backColorRgb =
          baseRowStyle.backColorRgb;

      currentRow++;
    }

    currentRow++;

    final int summaryLabelColumn = 1;
    final int summaryValueColumn = 3;

    if (args.startDate != null && args.endDate != null) {
      sheet
          .getRangeByIndex(currentRow, summaryLabelColumn)
          .setText('excel_report_period'.tr());
      sheet.getRangeByIndex(currentRow, summaryLabelColumn).cellStyle =
          totalLabelStyle;
      sheet.getRangeByIndex(currentRow, summaryValueColumn).setText(
          '${dateFormatter.format(args.startDate!)} - ${dateFormatter.format(args.endDate!)}');
      sheet.getRangeByIndex(currentRow, summaryValueColumn).cellStyle =
          totalValueStyle;
      sheet
          .getRangeByIndex(currentRow, summaryValueColumn)
          .cellStyle
          .numberFormat = numberStyle.numberFormat;
      currentRow++;
    }

    sheet
        .getRangeByIndex(currentRow, summaryLabelColumn)
        .setText('excel_total_income'.tr());
    sheet.getRangeByIndex(currentRow, summaryLabelColumn).cellStyle =
        totalLabelStyle;
    sheet
        .getRangeByIndex(currentRow, summaryValueColumn)
        .setNumber((args.income ?? 0).toDouble());
    sheet.getRangeByIndex(currentRow, summaryValueColumn).cellStyle =
        totalValueStyle;
    currentRow++;

    sheet
        .getRangeByIndex(currentRow, summaryLabelColumn)
        .setText('excel_total_outcome'.tr());
    sheet.getRangeByIndex(currentRow, summaryLabelColumn).cellStyle =
        totalLabelStyle;
    sheet
        .getRangeByIndex(currentRow, summaryValueColumn)
        .setNumber((args.outcome ?? 0).toDouble());
    sheet.getRangeByIndex(currentRow, summaryValueColumn).cellStyle =
        totalValueStyle;
    currentRow++;

    final double netCash = (args.income ?? 0) - (args.outcome ?? 0);
    sheet
        .getRangeByIndex(currentRow, summaryLabelColumn)
        .setText('excel_net_cash_flow'.tr());
    sheet.getRangeByIndex(currentRow, summaryLabelColumn).cellStyle =
        totalLabelStyle;
    sheet.getRangeByIndex(currentRow, summaryValueColumn).setNumber(netCash);
    sheet.getRangeByIndex(currentRow, summaryValueColumn).cellStyle =
        totalValueStyle;
    currentRow++;

    sheet
        .getRangeByIndex(currentRow, summaryLabelColumn)
        .setText('excel_final_total_cash'.tr());
    sheet.getRangeByIndex(currentRow, summaryLabelColumn).cellStyle =
        totalLabelStyle;
    sheet
        .getRangeByIndex(currentRow, summaryValueColumn)
        .setNumber((args.totalCash ?? 0).toDouble());
    sheet.getRangeByIndex(currentRow, summaryValueColumn).cellStyle =
        totalValueStyle;
    currentRow++;

    final List<int> bytes = workbook.saveAsStream();
    workbook.dispose();

    final String fileNamePrefix = 'cash_report_filename_prefix'.tr();
    final String datePart =
        args.startDate != null ? dateFormatter.format(args.startDate!) : 'all';
    final String endDatePart =
        args.endDate != null ? dateFormatter.format(args.endDate!) : 'today';
    final String fileName =
        '${fileNamePrefix}_${datePart}_to_${endDatePart}.xlsx';

    await saveFile(Uint8List.fromList(bytes), fileName);
    if (kIsWeb) {
      return File(fileName);
    }
    final sanitizedFileName = fileName.replaceAll(RegExp(r'[\\/*?:"<>|]'), '_');
    final tempDir = await getTemporaryDirectory();
    final localFilePath = '${tempDir.path}/$sanitizedFileName';
    final excelFile = File(localFilePath);
    await excelFile.writeAsBytes(Uint8List.fromList(bytes));

    return excelFile;
  }

  void _showGeneratingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showShareDownloadOptions(
    BuildContext context,
    File file,
    String reportName,
  ) async {
    return showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('report_ready_title'.tr().replaceFirst('{}', reportName)),
          content: Text('choose_action'.tr()),
          actions: <Widget>[
            TextButton(
              child: Text('download'.tr()),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _downloadFile(context, file, reportName);
              },
            ),
            TextButton(
              child: Text('share'.tr()),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _shareFile(context, file, reportName);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _shareFile(
    BuildContext context,
    File file,
    String reportName,
  ) async {
    try {
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)],
        subject: reportName,
        text: 'share_file_text'.tr(),
      ));
    } catch (e, s) {
      if (mounted) {
        errorSnackBar(
            context, 'share_file_failed'.tr().replaceFirst('{}', e.toString()));
        print(e);
        print(s);
      }
    }
  }

  Future<void> _downloadFile(
    BuildContext context,
    File tempFile,
    String reportName,
  ) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = p.basename(tempFile.path);
      final String targetPath = p.join(directory.path, fileName);

      final File targetFile = await tempFile.copy(targetPath);

      if (mounted) {
        successSnackBar(
            context, 'file_saved_to'.tr().replaceFirst('{}', targetFile.path));

        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(targetFile.path)],
            subject: reportName,
            text: 'report_downloaded_subject'.tr().replaceFirst(
                  '{}',
                  reportName,
                ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        errorSnackBar(
            context, 'save_file_failed'.tr().replaceFirst('{}', e.toString()));
      }
    }
  }

  void _onStartDateChanged(DateTime? date) {
    setState(() {
      startDate = date;
    });
  }

  void _onEndDateChanged(DateTime? date) {
    setState(() {
      endDate = date;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      body: ResponsiveBuilder(
        mobileBuilder: (context) => MobileCashLayout(
          isLoading: isLoading,
          transactions: transactions,
          totalCash: totalCash,
          income: income,
          outcome: outcome,
          errorMessage: errorMessage,
          startDate: startDate,
          endDate: endDate,
          onStartDateChanged: _onStartDateChanged,
          onEndDateChanged: _onEndDateChanged,
          onRefresh: _fetchCashInfo,
          onExportExcel: transactions.isEmpty ? null : _exportToExcel,
        ),
        desktopBuilder: (context) => DesktopCashLayout(
          isLoading: isLoading,
          transactions: transactions,
          totalCash: totalCash,
          income: income,
          outcome: outcome,
          errorMessage: errorMessage,
          startDate: startDate,
          endDate: endDate,
          onStartDateChanged: _onStartDateChanged,
          onEndDateChanged: _onEndDateChanged,
          onRefresh: _fetchCashInfo,
          onExportExcel: transactions.isEmpty ? null : _exportToExcel,
        ),
      ),
    );
  }
}

class CashScreenArguments {
  final List<CashTransaction> transactions;
  final double? totalCash;
  final double? income;
  final double? outcome;
  final DateTime? startDate;
  final DateTime? endDate;

  CashScreenArguments({
    required this.transactions,
    this.totalCash,
    this.income,
    this.outcome,
    this.startDate,
    this.endDate,
  });
}
