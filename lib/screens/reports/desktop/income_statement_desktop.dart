import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/models/report/income_statement_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';

class IncomeStatementDesktopScreen extends StatefulWidget {
  final IncomeStatementModel incomeStatement;
  final DateTime startDate;
  final DateTime endDate;
  final VoidCallback onDateRangeSelect;
  final DateFormat dateFormatter;

  const IncomeStatementDesktopScreen({
    Key? key,
    required this.incomeStatement,
    required this.startDate,
    required this.endDate,
    required this.onDateRangeSelect,
    required this.dateFormatter,
  }) : super(key: key);

  @override
  State<IncomeStatementDesktopScreen> createState() =>
      _IncomeStatementDesktopScreenState();
}

class _IncomeStatementDesktopScreenState
    extends State<IncomeStatementDesktopScreen> {
  int _hoveredCardIndex = -1;
  int _selectedExpenseCategoryIndex = -1;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, colorScheme),
          SizedBox(height: Sizes.height_25),
          _buildSummaryDashboard(context, colorScheme),
          SizedBox(height: Sizes.height_32),
          _buildFinancialHealthOverview(context, colorScheme),
          SizedBox(height: Sizes.height_32),
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Sizes.radius_15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: Sizes.blurRadius_10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تحليل الربحية',
                  style: TextStyle(
                    fontSize: Sizes.textSize_22,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                  ),
                ),
                SizedBox(height: Sizes.height_24),
                _buildProfitabilitySection(context, colorScheme),
              ],
            ),
          ),
          SizedBox(height: Sizes.height_32),
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Sizes.radius_15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: Sizes.blurRadius_10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تفاصيل المصاريف',
                  style: TextStyle(
                    fontSize: Sizes.textSize_22,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                  ),
                ),
                SizedBox(height: Sizes.height_24),
                _buildExpensesSection(context, colorScheme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer.withOpacity(0.3),
            colorScheme.primaryContainer.withOpacity(0.1),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'قائمة الارباح والخسارة',
                    style: TextStyle(
                      fontSize: Sizes.textSize_26,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: Sizes.height_5),
                  Text(
                    'ملخص شامل للأداء المالي خلال الفترة المحددة',
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
              _buildPeriodSelector(context, colorScheme),
            ],
          ),
          SizedBox(height: Sizes.height_15),
          Row(
            children: [
              _buildPeriodInfoCard(
                'من',
                widget.dateFormatter.format(widget.startDate),
                Icons.calendar_today_outlined,
                colorScheme,
              ),
              SizedBox(width: Sizes.width_12),
              _buildPeriodInfoCard(
                'إلى',
                widget.dateFormatter.format(widget.endDate),
                Icons.event_outlined,
                colorScheme,
              ),
              SizedBox(width: Sizes.width_12),
              _buildPeriodInfoCard(
                'المدة',
                '${widget.endDate.difference(widget.startDate).inDays + 1} يوم',
                Icons.date_range_outlined,
                colorScheme,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(BuildContext context, ColorScheme colorScheme) {
    return ElevatedButton.icon(
      onPressed: widget.onDateRangeSelect,
      icon: Icon(Icons.calendar_month, size: Sizes.iconSize_20),
      label: Text('تغيير الفترة'),
      style: ElevatedButton.styleFrom(
        foregroundColor: colorScheme.onPrimary,
        backgroundColor: colorScheme.primary,
        elevation: Sizes.elevation_2,
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16,
          vertical: Sizes.paddingAll_12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
      ),
    );
  }

  Widget _buildPeriodInfoCard(
      String label, String value, IconData icon, ColorScheme colorScheme) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_10,
          horizontal: Sizes.paddingAll_12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          border:
              Border.all(color: colorScheme.outlineVariant.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: Sizes.iconSize_18,
              color: colorScheme.primary.withOpacity(0.7),
            ),
            SizedBox(width: Sizes.width_8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: Sizes.textSize_12,
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                SizedBox(height: Sizes.height_2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryDashboard(BuildContext context, ColorScheme colorScheme) {
    final summary = widget.incomeStatement.summary;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: Sizes.blurRadius_12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ملخص الأداء المالي',
                style: TextStyle(
                  fontSize: Sizes.textSize_22,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
              _buildInsightBadge(
                summary.netIncome >= 0 ? 'أداء إيجابي' : 'أداء سلبي',
                summary.netIncome >= 0
                    ? Colors.green.shade700
                    : Colors.red.shade700,
              ),
            ],
          ),
          SizedBox(height: Sizes.height_24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSummaryCard(
                context,
                colorScheme,
                'المبيعات',
                numberFormatter.format(summary.totalRevenue),
                Icons.shopping_cart,
                colorScheme.primary,
                0,
              ),
              _buildSummaryCard(
                context,
                colorScheme,
                'إجمالي الربح',
                numberFormatter.format(summary.grossProfit),
                Icons.trending_up,
                Colors.blue,
                1,
              ),
              _buildSummaryCard(
                context,
                colorScheme,
                'المصروفات',
                numberFormatter.format(summary.totalExpenses),
                Icons.money_off,
                Colors.orange,
                2,
              ),
              _buildSummaryCard(
                context,
                colorScheme,
                'صافي الدخل',
                numberFormatter.format(summary.netIncome),
                Icons.account_balance_wallet,
                summary.netIncome >= 0 ? Colors.green : Colors.red,
                3,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_12,
        vertical: Sizes.paddingAll_6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.incomeStatement.summary.netIncome >= 0
                ? Icons.arrow_upward
                : Icons.arrow_downward,
            size: Sizes.iconSize_16,
            color: color,
          ),
          SizedBox(width: Sizes.width_4),
          Text(
            text,
            style: TextStyle(
              fontSize: Sizes.textSize_12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    ColorScheme colorScheme,
    String title,
    String value,
    IconData icon,
    Color iconColor,
    int index,
  ) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredCardIndex = index),
      onExit: (_) => setState(() => _hoveredCardIndex = -1),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        width: Sizes.width_200,
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        decoration: BoxDecoration(
          color: _hoveredCardIndex == index
              ? iconColor.withOpacity(0.05)
              : Colors.white,
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          border: Border.all(
            color: _hoveredCardIndex == index
                ? iconColor.withOpacity(0.5)
                : Colors.grey.shade200,
          ),
          boxShadow: _hoveredCardIndex == index
              ? [
                  BoxShadow(
                    color: iconColor.withOpacity(0.1),
                    blurRadius: Sizes.blurRadius_10,
                    offset: Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: Sizes.iconSize_22,
                  ),
                ),
                SizedBox(width: Sizes.width_10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: Sizes.textSize_16,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_15),
            Text(
              value,
              style: TextStyle(
                fontSize: Sizes.textSize_24,
                fontWeight: FontWeight.w600,
                color: _hoveredCardIndex == index
                    ? iconColor
                    : colorScheme.onSurface,
              ),
            ),
            SizedBox(height: Sizes.height_5),
            if (_hoveredCardIndex == index)
              Container(
                margin: EdgeInsets.only(top: Sizes.height_5),
                padding: EdgeInsets.symmetric(
                  vertical: Sizes.paddingAll_4,
                  horizontal: Sizes.paddingAll_8,
                ),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Sizes.radius_2),
                ),
                child: Text(
                  _getCardTooltip(index),
                  style: TextStyle(
                    fontSize: Sizes.textSize_12,
                    color: iconColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getCardTooltip(int index) {
    final summary = widget.incomeStatement.summary;
    switch (index) {
      case 0:
        return '${summary.orderCount} طلب';
      case 1:
        return 'هامش ربح ${summary.grossMarginPercentage.toStringAsFixed(1)}%';
      case 2:
        return '${(summary.totalExpenses / summary.totalRevenue * 100).toStringAsFixed(1)}% من المبيعات';
      case 3:
        return 'هامش ربح ${summary.netMarginPercentage.toStringAsFixed(1)}%';
      default:
        return '';
    }
  }

  Widget _buildFinancialHealthOverview(
      BuildContext context, ColorScheme colorScheme) {
    final summary = widget.incomeStatement.summary;
    final expenses = widget.incomeStatement.expenseDetails;

    final List<ExpenseCategoryModel> topExpenses = expenses.byCategory
        .sorted((a, b) => b.totalAmount.compareTo(a.totalAmount))
        .take(5)
        .toList();

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'تحليل مرئي للبيانات المالية',
            style: TextStyle(
              fontSize: Sizes.textSize_22,
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            ),
          ),
          SizedBox(height: Sizes.height_24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'توزيع المصاريف',
                      style: TextStyle(
                        fontSize: Sizes.textSize_18,
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: Sizes.height_16),
                    Container(
                      height: 300,
                      padding: EdgeInsets.all(Sizes.paddingAll_16),
                      child: Row(
                        children: [
                          // Expanded(
                          //   flex: 3,
                          //   child:
                          //       _buildExpensePieChart(topExpenses, colorScheme),
                          // ),
                          Expanded(
                            flex: 2,
                            child:
                                _buildExpenseLegend(topExpenses, colorScheme),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: Sizes.width_24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مؤشرات الأداء الرئيسية',
                      style: TextStyle(
                        fontSize: Sizes.textSize_18,
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: Sizes.height_16),
                    _buildMetricCard(
                      'نسبة الربح الإجمالي',
                      '${summary.grossMarginPercentage.toStringAsFixed(1)}%',
                      'تمثل نسبة الربح الإجمالي من إجمالي المبيعات',
                      summary.grossMarginPercentage > 30
                          ? Colors.green
                          : summary.grossMarginPercentage > 15
                              ? Colors.orange
                              : Colors.red,
                      Icons.trending_up,
                      colorScheme,
                    ),
                    SizedBox(height: Sizes.height_12),
                    _buildMetricCard(
                      'نسبة صافي الربح',
                      '${summary.netMarginPercentage.toStringAsFixed(1)}%',
                      'تمثل نسبة صافي الربح بعد خصم جميع المصاريف',
                      summary.netMarginPercentage > 15
                          ? Colors.green
                          : summary.netMarginPercentage > 5
                              ? Colors.orange
                              : Colors.red,
                      Icons.account_balance_wallet,
                      colorScheme,
                    ),
                    SizedBox(height: Sizes.height_12),
                    _buildMetricCard(
                      'نسبة المصاريف إلى الإيرادات',
                      '${(summary.totalExpenses / summary.totalRevenue * 100).toStringAsFixed(1)}%',
                      'نسبة إجمالي المصاريف من إجمالي المبيعات',
                      (summary.totalExpenses / summary.totalRevenue * 100) < 50
                          ? Colors.green
                          : (summary.totalExpenses /
                                      summary.totalRevenue *
                                      100) <
                                  70
                              ? Colors.orange
                              : Colors.red,
                      Icons.money_off,
                      colorScheme,
                    ),
                    SizedBox(height: Sizes.height_12),
                    _buildMetricCard(
                      'متوسط قيمة الطلب',
                      numberFormatter.format(summary.orderCount > 0
                          ? summary.totalRevenue / summary.orderCount
                          : 0),
                      'متوسط قيمة الطلب الواحد خلال الفترة',
                      Colors.blue,
                      Icons.shopping_cart,
                      colorScheme,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpensePieChart(
      List<ExpenseCategoryModel> expenses, ColorScheme colorScheme) {
    final List<Color> colors = [
      Colors.blue.shade400,
      Colors.green.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.teal.shade400,
      Colors.indigo.shade400,
      Colors.red.shade400,
    ];

    return Stack(
      alignment: Alignment.center,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: PieChart(
            PieChartData(
              sections: expenses.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final isSelected = index == _selectedExpenseCategoryIndex;

                return PieChartSectionData(
                  color: colors[index % colors.length],
                  value: item.totalAmount.toDouble(),
                  title: '',
                  radius: isSelected ? 80 : 70,
                  titleStyle: TextStyle(
                    fontSize: Sizes.textSize_14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      _selectedExpenseCategoryIndex = -1;
                      return;
                    }
                    _selectedExpenseCategoryIndex =
                        pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'المصاريف',
              style: TextStyle(
                fontSize: Sizes.textSize_14,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            Text(
              numberFormatter
                  .format(widget.incomeStatement.expenseDetails.total),
              style: TextStyle(
                fontSize: Sizes.textSize_16,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExpenseLegend(
      List<ExpenseCategoryModel> expenses, ColorScheme colorScheme) {
    final List<Color> colors = [
      Colors.blue.shade400,
      Colors.green.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.teal.shade400,
      Colors.indigo.shade400,
      Colors.red.shade400,
    ];

    double totalExpenses =
        widget.incomeStatement.expenseDetails.total.toDouble();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: expenses.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final isSelected = index == _selectedExpenseCategoryIndex;
        final percentage =
            totalExpenses > 0 ? (item.totalAmount / totalExpenses * 100) : 0.0;

        return MouseRegion(
          onEnter: (_) => setState(() => _selectedExpenseCategoryIndex = index),
          onExit: (_) => setState(() => _selectedExpenseCategoryIndex = -1),
          child: Container(
            margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_4),
            padding: EdgeInsets.all(Sizes.paddingAll_8),
            decoration: BoxDecoration(
              color: isSelected
                  ? colors[index % colors.length].withOpacity(0.1)
                  : null,
              borderRadius: BorderRadius.circular(Sizes.radius_8),
              border: isSelected
                  ? Border.all(color: colors[index % colors.length], width: 1)
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: Sizes.size_15,
                  height: Sizes.size_15,
                  decoration: BoxDecoration(
                    color: colors[index % colors.length],
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: Sizes.width_8),
                Expanded(
                  child: Text(
                    item.category,
                    style: TextStyle(
                      fontSize: Sizes.textSize_12,
                      fontWeight:
                          isSelected ? FontWeight.w500 : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: Sizes.textSize_12,
                    fontWeight: FontWeight.w500,
                    color: isSelected
                        ? colors[index % colors.length]
                        : colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMetricCard(String title, String value, String description,
      Color statusColor, IconData icon, ColorScheme colorScheme) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.05),
            blurRadius: Sizes.blurRadius_5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Icon(
              icon,
              color: statusColor,
              size: Sizes.iconSize_20,
            ),
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
                SizedBox(height: Sizes.height_5),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: Sizes.textSize_18,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
                SizedBox(height: Sizes.height_4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: Sizes.textSize_12,
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfitabilitySection(
      BuildContext context, ColorScheme colorScheme) {
    final summary = widget.incomeStatement.summary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFinancialDataRow(
          'الإيرادات',
          summary.totalRevenue,
          Icons.payments,
          colorScheme,
          summary.totalRevenue > 0 ? 100 : 0,
        ),
        _buildFinancialDataRow(
          'تكلفة المبيعات',
          summary.totalCostOfSales,
          Icons.shopping_bag,
          colorScheme,
          summary.totalRevenue > 0
              ? summary.totalCostOfSales / summary.totalRevenue * 100
              : 0,
        ),
        Divider(height: Sizes.height_30, thickness: 1.5),
        _buildFinancialDataRow(
          'إجمالي الربح',
          summary.grossProfit,
          Icons.trending_up,
          colorScheme,
          summary.totalRevenue > 0
              ? summary.grossProfit / summary.totalRevenue * 100
              : 0,
          isBold: true,
          valueColor: Colors.blue.shade700,
        ),
        Padding(
          padding: EdgeInsets.only(right: Sizes.paddingAll_30),
          child: _buildPercentageRow(
            'نسبة إجمالي الربح',
            summary.grossMarginPercentage,
            valueColor: Colors.blue.shade700,
          ),
        ),
        SizedBox(height: Sizes.height_15),
        _buildFinancialDataRow(
          'المصروفات',
          summary.totalExpenses,
          Icons.money_off,
          colorScheme,
          summary.totalRevenue > 0
              ? summary.totalExpenses / summary.totalRevenue * 100
              : 0,
          valueColor: Colors.orange.shade700,
        ),
        Divider(height: Sizes.height_30, thickness: 1.5),
        _buildFinancialDataRow(
          'صافي الدخل',
          summary.netIncome,
          Icons.account_balance_wallet,
          colorScheme,
          summary.totalRevenue > 0
              ? summary.netIncome / summary.totalRevenue * 100
              : 0,
          isBold: true,
          valueColor:
              summary.netIncome >= 0 ? Colors.green.shade700 : Colors.red,
        ),
        Padding(
          padding: EdgeInsets.only(right: Sizes.paddingAll_30),
          child: _buildPercentageRow(
            'نسبة صافي الربح',
            summary.netMarginPercentage,
            valueColor: summary.netMarginPercentage >= 0
                ? Colors.green.shade700
                : Colors.red,
          ),
        ),
        SizedBox(height: Sizes.height_30),
        if (summary.netIncome > 0)
          _buildAnalysisCard(
            'تحليل الأداء',
            'تحقق الشركة ربحًا صافيًا جيدًا. نسبة صافي الربح ${summary.netMarginPercentage.toStringAsFixed(1)}% تشير إلى أداء مالي جيد.',
            'نسبة إجمالي الربح ${summary.grossMarginPercentage.toStringAsFixed(1)}% تعكس كفاءة في إدارة تكاليف المبيعات.',
            Icons.insights,
            Colors.green,
            colorScheme,
          )
        else
          _buildAnalysisCard(
            'تحليل الأداء',
            'تواجه الشركة تحديات في تحقيق الربحية. صافي الخسارة يبلغ ${numberFormatter.format(summary.netIncome.abs())}.',
            'يوصى بمراجعة بنود المصروفات وخاصة التي تمثل نسبة كبيرة من إجمالي المصروفات.',
            Icons.warning_amber,
            Colors.red,
            colorScheme,
          ),
      ],
    );
  }

  Widget _buildFinancialDataRow(
    String label,
    num value,
    IconData icon,
    ColorScheme colorScheme,
    num percentage, {
    bool isBold = false,
    Color? valueColor,
  }) {
    final formattedValue = numberFormatter.format(value);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_8),
            decoration: BoxDecoration(
              color: (valueColor ?? colorScheme.primary).withOpacity(0.1),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Icon(icon,
                color: valueColor ?? colorScheme.primary,
                size: Sizes.iconSize_20),
          ),
          SizedBox(width: Sizes.width_16),
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? Sizes.textSize_18 : Sizes.textSize_16,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formattedValue,
                style: TextStyle(
                  fontSize: isBold ? Sizes.textSize_18 : Sizes.textSize_16,
                  fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                  color: valueColor,
                ),
              ),
              if (percentage > 0)
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: Sizes.textSize_12,
                    color: valueColor ?? colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
            ],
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

  Widget _buildAnalysisCard(
    String title,
    String mainPoint,
    String secondaryPoint,
    IconData icon,
    Color color,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: Sizes.iconSize_24),
              SizedBox(width: Sizes.width_10),
              Text(
                title,
                style: TextStyle(
                  fontSize: Sizes.textSize_18,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_12),
          Text(
            mainPoint,
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            secondaryPoint,
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesSection(BuildContext context, ColorScheme colorScheme) {
    final expenses = widget.incomeStatement.expenseDetails;
    final totalRevenue = widget.incomeStatement.summary.totalRevenue;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildExpenseMetricCard(
                'إجمالي المصروفات',
                numberFormatter.format(expenses.total),
                'إجمالي جميع المصاريف خلال الفترة',
                Colors.orange,
                Icons.money_off,
                colorScheme,
              ),
            ),
            SizedBox(width: Sizes.width_16),
            Expanded(
              child: _buildExpenseMetricCard(
                'نسبة المصاريف من الإيرادات',
                totalRevenue > 0
                    ? '${(expenses.total / totalRevenue * 100).toStringAsFixed(1)}%'
                    : 'N/A',
                'نسبة المصاريف من إجمالي الإيرادات',
                totalRevenue > 0 && (expenses.total / totalRevenue * 100 < 50)
                    ? Colors.green
                    : Colors.orange,
                Icons.pie_chart,
                colorScheme,
              ),
            ),
            SizedBox(width: Sizes.width_16),
            Expanded(
              child: _buildExpenseMetricCard(
                'عدد المعاملات',
                expenses.byCategory
                    .fold(0, (sum, cat) => sum + cat.transactionCount)
                    .toString(),
                'إجمالي عدد معاملات المصاريف',
                colorScheme.secondary,
                Icons.receipt_long,
                colorScheme,
              ),
            ),
          ],
        ),
        SizedBox(height: Sizes.height_24),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_14),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.1),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Sizes.radius_8),
                    topRight: Radius.circular(Sizes.radius_8),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(width: Sizes.width_10),
                    Text(
                      'الفئة',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                        fontSize: Sizes.textSize_16,
                      ),
                    ),
                    Spacer(),
                    SizedBox(
                      width: Sizes.width_120,
                      child: Text(
                        'المبلغ',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                          fontSize: Sizes.textSize_16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      width: Sizes.width_120,
                      child: Text(
                        'النسبة',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                          fontSize: Sizes.textSize_16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      width: Sizes.width_90,
                      child: Text(
                        'المعاملات',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                          fontSize: Sizes.textSize_16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1),
              ...expenses.byCategory.asMap().entries.map((entry) {
                final index = entry.key;
                final category = entry.value;
                final percentage = expenses.total > 0
                    ? (category.totalAmount / expenses.total * 100)
                    : 0.0;

                return _buildEnhancedExpenseRow(
                  category,
                  colorScheme,
                  index,
                  percentage,
                );
              }),
              Divider(height: 1, thickness: 1),
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withAlpha(20),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(Sizes.radius_8),
                    bottomRight: Radius.circular(Sizes.radius_8),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      'إجمالي المصروفات',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: Sizes.textSize_18,
                      ),
                    ),
                    Spacer(),
                    Container(
                      width: Sizes.width_120,
                      child: Text(
                        numberFormatter.format(expenses.total),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: Sizes.textSize_18,
                          color: Colors.red.shade700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Container(
                      width: Sizes.width_120,
                      child: Text(
                        '100%',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: Sizes.textSize_18,
                          color: Colors.red.shade700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Container(
                      width: Sizes.width_90,
                      child: Text(
                        expenses.byCategory
                            .fold(0, (sum, cat) => sum + cat.transactionCount)
                            .toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: Sizes.textSize_18,
                          color: Colors.red.shade700,
                        ),
                        textAlign: TextAlign.center,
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

  Widget _buildExpenseMetricCard(
    String title,
    String value,
    String description,
    Color statusColor,
    IconData icon,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
                child: Icon(
                  icon,
                  color: statusColor,
                  size: Sizes.iconSize_20,
                ),
              ),
              SizedBox(width: Sizes.width_10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_12),
          Text(
            value,
            style: TextStyle(
              fontSize: Sizes.textSize_20,
              fontWeight: FontWeight.w600,
              color: statusColor,
            ),
          ),
          SizedBox(height: Sizes.height_5),
          Text(
            description,
            style: TextStyle(
              fontSize: Sizes.textSize_12,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedExpenseRow(
    ExpenseCategoryModel category,
    ColorScheme colorScheme,
    int index,
    double percentage,
  ) {
    return Container(
      color: _hoveredCardIndex == index
          ? colorScheme.primaryContainer.withOpacity(0.05)
          : null,
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_12,
        horizontal: Sizes.paddingAll_16,
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.label,
                  size: Sizes.iconSize_20,
                  color: _hoveredCardIndex == index
                      ? colorScheme.primary
                      : colorScheme.primary.withOpacity(0.6),
                ),
                SizedBox(width: Sizes.width_12),
                Expanded(
                  child: Text(
                    category.category,
                    style: TextStyle(
                      fontSize: Sizes.textSize_16,
                      fontWeight: _hoveredCardIndex == index
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: Sizes.width_120,
            child: Text(
              numberFormatter.format(category.totalAmount),
              style: TextStyle(
                fontSize: Sizes.textSize_16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Container(
            width: Sizes.width_120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: Sizes.width_60,
                  child: Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [
                      Container(
                        height: Sizes.size_8,
                        width: Sizes.width_60,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(Sizes.radius_10),
                        ),
                      ),
                      Container(
                        height: Sizes.size_8,
                        width: Sizes.width_60 * (percentage / 100),
                        decoration: BoxDecoration(
                          color: _getExpenseColor(percentage),
                          borderRadius: BorderRadius.circular(Sizes.radius_10),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: Sizes.width_8),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    color: _getExpenseColor(percentage),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: Sizes.width_90,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingAll_8,
                vertical: Sizes.paddingAll_2,
              ),
              decoration: BoxDecoration(
                color: _hoveredCardIndex == index
                    ? colorScheme.primaryContainer.withOpacity(0.3)
                    : colorScheme.primaryContainer.withOpacity(0.1),
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
              child: Text(
                '${category.transactionCount}',
                style: TextStyle(
                  fontSize: Sizes.textSize_14,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getExpenseColor(double percentage) {
    if (percentage >= 30) {
      return Colors.red.shade700;
    } else if (percentage >= 15) {
      return Colors.orange.shade700;
    } else {
      return Colors.green.shade700;
    }
  }
}
