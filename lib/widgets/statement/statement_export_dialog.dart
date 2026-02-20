import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/utils/contact_statement_service.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// StatementExporter handles statement generation functionality
/// for both customers and vendors.
class StatementExporter {
  /// Shows a dialog with options to select date range and export format.
  /// Returns the generated file if successful, null otherwise.
  static Future<void> showExportDialog(
    BuildContext context, {
    required dynamic contactId,
    required String contactName,
    bool isVendor = false,
  }) async {
    // Date range state variables
    DateTime? startDate;
    DateTime? endDate;
    int? startDay;
    int? startMonth;
    int? startYear;
    int? endDay;
    int? endMonth;
    int? endYear;

    // Initialize with default values (current month)
    final now = DateTime.now();
    startDay = 1;
    startMonth = now.month;
    startYear = now.year;
    endDay = now.day;
    endMonth = now.month;
    endYear = now.year;

    bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                isVendor ? 'كشف حساب المورد' : 'كشف حساب العميل',
                textAlign: TextAlign.center,
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Start date selection
                    DateDropdowns(
                      title: 'تاريخ البداية',
                      selectedDay: startDay,
                      selectedMonth: startMonth,
                      selectedYear: startYear,
                      yearsInPast: 5,
                      yearsInFuture: 2,
                      onDayChanged: (value) {
                        setState(() => startDay = value);
                      },
                      onMonthChanged: (value) {
                        setState(() {
                          startMonth = value;
                          // Update max days if month changes
                          final daysInMonth =
                              DateDropdowns.daysInMonth(startYear, startMonth);
                          if (startDay != null && startDay! > daysInMonth) {
                            startDay = daysInMonth;
                          }
                        });
                      },
                      onYearChanged: (value) {
                        setState(() => startYear = value);
                      },
                    ),
                    SizedBox(height: Sizes.height_16),

                    // End date selection
                    DateDropdowns(
                      title: 'تاريخ النهاية',
                      selectedDay: endDay,
                      selectedMonth: endMonth,
                      selectedYear: endYear,
                      yearsInPast: 5,
                      yearsInFuture: 2,
                      onDayChanged: (value) {
                        setState(() => endDay = value);
                      },
                      onMonthChanged: (value) {
                        setState(() {
                          endMonth = value;
                          // Update max days if month changes
                          final daysInMonth =
                              DateDropdowns.daysInMonth(endYear, endMonth);
                          if (endDay != null && endDay! > daysInMonth) {
                            endDay = daysInMonth;
                          }
                        });
                      },
                      onYearChanged: (value) {
                        setState(() => endYear = value);
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('إلغاء'),
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                ),
                ElevatedButton(
                  child: const Text('تصدير Excel'),
                  onPressed: () {
                    Navigator.of(context).pop(true);
                  },
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      // Create DateTime objects from selected values
      try {
        if (startDay != null && startMonth != null && startYear != null) {
          startDate = DateTime(startYear!, startMonth!, startDay!);
        }

        if (endDay != null && endMonth != null && endYear != null) {
          endDate = DateTime(endYear!, endMonth!, endDay!);
        }

        // Generate statement with selected date range
        await _generateAndShareStatement(
          context,
          contactId: contactId,
          contactName: contactName,
          startDate: startDate,
          endDate: endDate,
        );
      } catch (e) {
        if (context.mounted) {
          errorSnackBar('خطأ في تاريخ البداية أو النهاية');
        }
      }
    }
  }

  /// Generate statement and show share options
  static Future<void> _generateAndShareStatement(
    BuildContext context, {
    required dynamic contactId,
    required String contactName,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Show loading indicator
    _showGeneratingDialog(context);

    File? statementFile;
    try {
      // Generate the statement file
      statementFile = await ContactStatementService.generateExcelStatement(
        contactId,
        startDate: startDate,
        endDate: endDate,
      );

      // Hide loading indicator
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // If file generation was successful, show options
      if (context.mounted && !kIsWeb) {
        await _showShareDownloadOptions(context, statementFile, contactName);
      }
    } catch (e) {
      // Hide loading indicator
      if (context.mounted) {
        Navigator.of(context).pop();
        errorSnackBar('فشل في إنشاء كشف الحساب: ${e.toString()}');
      }
    }
  }

  /// Shows a loading dialog while generating the statement
  static void _showGeneratingDialog(BuildContext context) {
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
              const Text(
                'جاري إنشاء كشف الحساب...',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Shows a dialog with Share and Download options for the generated file.
  static Future<void> _showShareDownloadOptions(
    BuildContext context,
    File file,
    String contactName,
  ) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('كشف الحساب جاهز'),
          content: const Text('اختر الإجراء المطلوب:'),
          actions: <Widget>[
            TextButton(
              child: const Text('تحميل'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                _downloadFile(context, file, contactName);
              },
            ),
            TextButton(
              child: const Text('مشاركة'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                _shareFile(context, file, contactName);
              },
            ),
          ],
        );
      },
    );
  }

  /// Shares the provided file using the share_plus package.
  static Future<void> _shareFile(
    BuildContext context,
    File file,
    String contactName,
  ) async {
    try {
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'كشف حساب $contactName',
      );
    } catch (e) {
      if (context.mounted) {
        errorSnackBar('فشل في مشاركة الملف: ${e.toString()}');
      }
    }
  }

  /// Downloads the provided file using path_provider for better cross-platform support.
  static Future<void> _downloadFile(
    BuildContext context,
    File file,
    String contactName,
  ) async {
    try {
      // Get a proper directory for saving files
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = p.basename(file.path);
      final String targetPath = p.join(directory.path, fileName);

      // Copy the file to the target location
      final File targetFile = await file.copy(targetPath);

      if (context.mounted) {
        successSnackBar('تم حفظ الملف بنجاح في: ${targetFile.path}');

        // Open the containing folder to show the user where the file is
        await Share.shareXFiles(
          [XFile(targetFile.path)],
          subject: 'كشف حساب $contactName',
        );
      }
    } catch (e) {
      if (context.mounted) {
        errorSnackBar('فشل في حفظ الملف: ${e.toString()}');
      }
    }
  }
}
