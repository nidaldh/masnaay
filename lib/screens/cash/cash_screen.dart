import 'package:flutter/material.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:mahaly/screens/cash/desktop_cash_layout.dart';
import 'package:mahaly/screens/cash/mobile_cash_layout.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/responsive_utils.dart';

class CashInfoScreen extends StatefulWidget {
  const CashInfoScreen({super.key});

  @override
  _CashInfoScreenState createState() => _CashInfoScreenState();
}

class _CashInfoScreenState extends State<CashInfoScreen> {
  bool isLoading = true;
  List<CashTransaction> transactions = [];
  double? totalCash = 0.0;
  double? income = 0.0;
  double? outcome = 0.0;
  String? errorMessage;
  int? selectedYear = DateTime.now().year;
  int? selectedMonth = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    _fetchCashInfo();
  }

  Future<void> _fetchCashInfo() async {
    setState(() => isLoading = true);

    try {
      final response = await ApiClient.get(
        '/api/v1/cash',
        query: {
          'year': selectedYear,
          'month': selectedMonth,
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
          errorMessage = 'حدث خطأ في جلب البيانات.';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'خطأ في الاتصال بالخادم.';
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _onYearChanged(int? year) {
    setState(() {
      selectedYear = year;
    });
  }

  void _onMonthChanged(int? month) {
    setState(() {
      selectedMonth = month;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'تقرير الكاشير',
      body: ResponsiveBuilder(
        mobileBuilder: (context) => MobileCashLayout(
          isLoading: isLoading,
          transactions: transactions,
          totalCash: totalCash,
          income: income,
          outcome: outcome,
          errorMessage: errorMessage,
          selectedYear: selectedYear,
          selectedMonth: selectedMonth,
          onYearChanged: _onYearChanged,
          onMonthChanged: _onMonthChanged,
          onRefresh: _fetchCashInfo,
        ),
        desktopBuilder: (context) => DesktopCashLayout(
          isLoading: isLoading,
          transactions: transactions,
          totalCash: totalCash,
          income: income,
          outcome: outcome,
          errorMessage: errorMessage,
          selectedYear: selectedYear,
          selectedMonth: selectedMonth,
          onYearChanged: _onYearChanged,
          onMonthChanged: _onMonthChanged,
          onRefresh: _fetchCashInfo,
        ),
      ),
    );
  }
}
