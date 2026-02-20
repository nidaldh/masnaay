import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/models/report/income_statement_model.dart';
import 'package:mahaly/providers/report_provider.dart';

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
  final DateFormat _dateFormatter = DateFormat('yyyy-MM-dd');
  final NumberFormat _currencyFormat = NumberFormat('#,##0.00', 'en_US');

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
        _dateFormatter.format(_startDate),
        _dateFormatter.format(_endDate),
      );

      setState(() {
        _incomeStatement = statement;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      errorSnackBar(e.toString());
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
    final colorScheme = Theme.of(context).colorScheme;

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
              : SingleChildScrollView(
                  padding: EdgeInsets.all(Sizes.paddingAll_16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDateRangeDisplay(colorScheme),
                      SizedBox(height: Sizes.height_16),
                      _buildSummarySection(colorScheme),
                      SizedBox(height: Sizes.height_25),
                      _buildProfitabilitySection(colorScheme),
                      SizedBox(height: Sizes.height_25),
                      _buildExpensesSection(colorScheme),
                    ],
                  ),
                ),
    );
  }

  Widget _buildDateRangeDisplay(ColorScheme colorScheme) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_5,
        horizontal: Sizes.paddingAll_5,
      ),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        border: Border.all(color: colorScheme.primaryContainer),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'الفترة:',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: Sizes.textSize_16,
            ),
          ),
          Text(
            '${_dateFormatter.format(_startDate)} - ${_dateFormatter.format(_endDate)}',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: Sizes.textSize_14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(ColorScheme colorScheme) {
    final summary = _incomeStatement!.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ملخص',
          style: TextStyle(
            fontSize: Sizes.textSize_20,
            fontWeight: FontWeight.w500,
            color: colorScheme.primary,
          ),
        ),
        SizedBox(height: Sizes.height_10),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                colorScheme,
                'المبيعات',
                _currencyFormat.format(summary.totalRevenue),
                Icons.shopping_cart,
                colorScheme.primary,
              ),
            ),
            SizedBox(width: Sizes.width_12),
            Expanded(
              child: _buildSummaryCard(
                colorScheme,
                'صافي الدخل',
                _currencyFormat.format(summary.netIncome),
                Icons.account_balance_wallet,
                summary.netIncome >= 0 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        SizedBox(height: Sizes.height_10),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                colorScheme,
                'المصروفات',
                _currencyFormat.format(summary.totalExpenses),
                Icons.money_off,
                Colors.orange,
              ),
            ),
            SizedBox(width: Sizes.width_12),
            Expanded(
              child: _buildSummaryCard(
                colorScheme,
                'عدد الطلبات',
                summary.orderCount.toString(),
                Icons.receipt_long,
                colorScheme.secondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    ColorScheme colorScheme,
    String title,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: Sizes.radius_8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: Sizes.iconSize_20),
              SizedBox(width: Sizes.width_8),
              Text(
                title,
                style: TextStyle(
                  fontSize: Sizes.textSize_14,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_10),
          Text(
            value,
            style: TextStyle(
              fontSize: Sizes.textSize_20,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfitabilitySection(ColorScheme colorScheme) {
    final summary = _incomeStatement!.summary;
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: Sizes.radius_8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.pie_chart, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              Text(
                'تحليل الربحية',
                style: TextStyle(
                  fontSize: Sizes.textSize_18,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_16),
          _buildMetricRow('الإيرادات', summary.totalRevenue),
          _buildMetricRow('تكلفة المبيعات', summary.totalCostOfSales),
          Divider(height: Sizes.height_25),
          _buildMetricRow('إجمالي الربح', summary.grossProfit, isBold: true),
          _buildPercentageRow(
            'نسبة إجمالي الربح',
            summary.grossMarginPercentage,
          ),
          SizedBox(height: Sizes.height_8),
          _buildMetricRow('المصروفات', summary.totalExpenses),
          Divider(height: Sizes.height_25),
          _buildMetricRow(
            'صافي الدخل',
            summary.netIncome,
            isBold: true,
            valueColor:
                summary.netIncome >= 0 ? Colors.green.shade700 : Colors.red,
          ),
          _buildPercentageRow(
            'نسبة صافي الربح',
            summary.netMarginPercentage,
            valueColor: summary.netMarginPercentage >= 0
                ? Colors.green.shade700
                : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(
    String label,
    num value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? Sizes.textSize_16 : Sizes.textSize_14,
              fontWeight: isBold ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
          Text(
            _currencyFormat.format(value),
            style: TextStyle(
              fontSize: isBold ? Sizes.textSize_16 : Sizes.textSize_14,
              fontWeight: isBold ? FontWeight.w500 : FontWeight.w400,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPercentageRow(
    String label,
    num percentage, {
    Color? valueColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: FontWeight.w400,
              fontStyle: FontStyle.italic,
            ),
          ),
          Text(
            '${percentage.toStringAsFixed(2)}%',
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: FontWeight.w500,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesSection(ColorScheme colorScheme) {
    final expenses = _incomeStatement!.expenseDetails;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ' المصاريف ',
          style: TextStyle(
            fontSize: Sizes.textSize_20,
            fontWeight: FontWeight.w500,
            color: colorScheme.primary,
          ),
        ),
        SizedBox(height: Sizes.height_10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Sizes.radius_10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: Sizes.radius_8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الفئة',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: colorScheme.primary,
                      ),
                    ),
                    Text(
                      'المبلغ',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1),
              ...expenses.byCategory
                  .map((category) => _buildExpenseRow(category)),
              Divider(height: 1),
              Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'إجمالي المصروفات',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: Sizes.textSize_16,
                      ),
                    ),
                    Text(
                      _currencyFormat.format(expenses.total),
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: Sizes.textSize_16,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpenseRow(ExpenseCategoryModel category) {
    return InkWell(
      onTap: () {
        // Could navigate to expense category details
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_5,
          horizontal: Sizes.paddingAll_5,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(Icons.label,
                      size: Sizes.iconSize_20, color: Colors.grey),
                  SizedBox(width: Sizes.width_8),
                  Expanded(
                    child: Text(
                      category.category,
                      style: TextStyle(fontSize: Sizes.textSize_14),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Text(
                  _currencyFormat.format(category.totalAmount),
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: Sizes.width_5),
                Text(
                  '(${category.transactionCount})',
                  style: TextStyle(
                    fontSize: Sizes.textSize_12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
