import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/models/report/income_statement_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class IncomeStatementMobileScreen extends StatelessWidget {
  final IncomeStatementModel incomeStatement;
  final DateTime startDate;
  final DateTime endDate;
  final VoidCallback onDateRangeSelect;
  final DateFormat dateFormatter;

  const IncomeStatementMobileScreen({
    Key? key,
    required this.incomeStatement,
    required this.startDate,
    required this.endDate,
    required this.onDateRangeSelect,
    required this.dateFormatter,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDateRangeDisplay(context, colorScheme),
          SizedBox(height: Sizes.height_16),
          _buildSummarySection(context, colorScheme),
          SizedBox(height: Sizes.height_25),
          _buildProfitabilitySection(context, colorScheme),
          SizedBox(height: Sizes.height_25),
          _buildExpensesSection(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildDateRangeDisplay(BuildContext context, ColorScheme colorScheme) {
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
            '${dateFormatter.format(startDate)} - ${dateFormatter.format(endDate)}',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: Sizes.textSize_14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context, ColorScheme colorScheme) {
    final summary = incomeStatement.summary;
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
                numberFormatter.format(summary.totalRevenue),
                Icons.shopping_cart,
                colorScheme.primary,
              ),
            ),
            SizedBox(width: Sizes.width_12),
            Expanded(
              child: _buildSummaryCard(
                colorScheme,
                'صافي الدخل',
                numberFormatter.format(summary.netIncome),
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
                numberFormatter.format(summary.totalExpenses),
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

  Widget _buildProfitabilitySection(
      BuildContext context, ColorScheme colorScheme) {
    final summary = incomeStatement.summary;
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
            numberFormatter.format(value),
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

  Widget _buildExpensesSection(BuildContext context, ColorScheme colorScheme) {
    final expenses = incomeStatement.expenseDetails;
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
                      numberFormatter.format(expenses.total),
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
                  numberFormatter.format(category.totalAmount),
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
