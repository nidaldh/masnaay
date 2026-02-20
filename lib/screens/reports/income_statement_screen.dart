import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/models/report/income_statement_model.dart';
import 'package:mahaly/providers/report_provider.dart';
import 'package:mahaly/screens/reports/desktop/income_statement_desktop.dart';
import 'package:mahaly/screens/reports/mobile/income_statement_mobile.dart';
import 'package:mahaly/utils/responsive_utils.dart';

class IncomeStatementScreen extends StatefulWidget {
  const IncomeStatementScreen({super.key});

  @override
  State<IncomeStatementScreen> createState() => _IncomeStatementScreenState();
}

class _IncomeStatementScreenState extends State<IncomeStatementScreen> {
  bool _isLoading = true;
  IncomeStatementModel? _incomeStatement;
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    // Default to current month
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month + 1, 0);
    _fetchIncomeStatement();
  }

  Future<void> _fetchIncomeStatement() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final reportProvider =
          Provider.of<ReportProvider>(context, listen: false);
      final statement = await reportProvider.fetchIncomeStatement(
        dateFormatter.format(_startDate),
        dateFormatter.format(_endDate),
      );

      setState(() {
        _incomeStatement = statement;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      errorSnackBar(context, e.toString());
    }
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(DateTime.now().year, DateTime.now().month + 1),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Theme.of(context).colorScheme.primary,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _fetchIncomeStatement();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'قائمة الارباح او الخسارة',
      actions: [
        IconButton(
          icon: const Icon(Icons.calendar_today),
          onPressed: _selectDateRange,
          tooltip: 'اختر الفترة',
        ),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _incomeStatement == null
              ? Center(
                  child: Text(
                    'لا توجد بيانات متاحة',
                    style: TextStyle(fontSize: Sizes.textSize_18),
                  ),
                )
              : ResponsiveBuilder(
                  mobileBuilder: (context) => IncomeStatementMobileScreen(
                    incomeStatement: _incomeStatement!,
                    startDate: _startDate,
                    endDate: _endDate,
                    onDateRangeSelect: _selectDateRange,
                    dateFormatter: dateFormatter,
                  ),
                  desktopBuilder: (context) => IncomeStatementDesktopScreen(
                    incomeStatement: _incomeStatement!,
                    startDate: _startDate,
                    endDate: _endDate,
                    onDateRangeSelect: _selectDateRange,
                    dateFormatter: dateFormatter,
                  ),
                ),
    );
  }
}
