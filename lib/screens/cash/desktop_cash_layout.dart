import 'package:flutter/material.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';

class DesktopCashLayout extends StatelessWidget {
  final bool isLoading;
  final List<CashTransaction> transactions;
  final double? totalCash;
  final double? income;
  final double? outcome;
  final String? errorMessage;
  final int? selectedYear;
  final int? selectedMonth;
  final Function(int?) onYearChanged;
  final Function(int?) onMonthChanged;
  final VoidCallback onRefresh;

  const DesktopCashLayout({
    super.key,
    required this.isLoading,
    required this.transactions,
    required this.totalCash,
    required this.income,
    required this.outcome,
    required this.errorMessage,
    required this.selectedYear,
    required this.selectedMonth,
    required this.onYearChanged,
    required this.onMonthChanged,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    if (isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: Sizes.size_60,
              height: Sizes.size_60,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
              ),
            ),
            SizedBox(height: Sizes.height_24),
            Text(
              'جاري تحميل البيانات...',
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(Sizes.paddingAll_24),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(Sizes.radius_12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: Sizes.iconSize_65),
              SizedBox(height: Sizes.height_16),
              Text(
                errorMessage!,
                style: theme.textTheme.titleLarge?.copyWith(color: Colors.red),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: Sizes.height_24),
              ElevatedButton.icon(
                icon: Icon(Icons.refresh),
                label: Text('إعادة المحاولة'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_24,
                    vertical: Sizes.paddingAll_16,
                  ),
                ),
                onPressed: onRefresh,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top section with header and filter controls
        Container(
          padding: EdgeInsets.fromLTRB(Sizes.paddingAll_32, Sizes.paddingAll_24, Sizes.paddingAll_32, Sizes.paddingAll_16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                offset: Offset(0, Sizes.offset_2),
                blurRadius: Sizes.blurRadius_5,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Header
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تقرير الكاشير',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'نظرة عامة على حركات النقود والمعاملات المالية',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Filter controls
                  Card(
                    elevation: Sizes.elevation_1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_12),
                      side: BorderSide(
                        color: theme.dividerColor.withOpacity(0.3),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(Sizes.paddingAll_16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: Sizes.width_150,
                            child: buildDropdown<int>(
                              label: 'السنة',
                              items: generateYears(2024, DateTime.now().year),
                              value: selectedYear,
                              onChanged: onYearChanged,
                              validator: (value) {
                                if (value == null) return 'الرجاء اختيار السنة';
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: Sizes.width_16),
                          SizedBox(
                            width: Sizes.width_150,
                            child: buildDropdown<int>(
                              label: 'الشهر',
                              items: List.generate(12, (index) => index + 1),
                              value: selectedMonth,
                              onChanged: onMonthChanged,
                              validator: (value) {
                                if (value == null) return 'الرجاء اختيار الشهر';
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: Sizes.width_16),
                          ElevatedButton.icon(
                            icon: Icon(Icons.refresh),
                            label: Text('تحديث'),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                horizontal: Sizes.paddingAll_24,
                                vertical: Sizes.paddingAll_16,
                              ),
                              elevation: Sizes.elevation_2,
                            ),
                            onPressed: onRefresh,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Main content - expandable to fill available space
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(Sizes.paddingAll_32, Sizes.paddingAll_24, Sizes.paddingAll_32, Sizes.paddingAll_32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary cards in a row with nice shadows and animations
                SizedBox(
                  height: Sizes.height_180,
                  child: Row(
                    children: [
                      _buildSummaryCard(
                        context,
                        title: 'الدخل',
                        amount: income ?? 0,
                        icon: Icons.trending_up,
                        color: Colors.green,
                        animationDelay: 0,
                        iconBackgroundColor: Colors.green.withOpacity(0.1),
                        subtext: 'مجموع المبالغ المستلمة',
                      ),
                      SizedBox(width: Sizes.width_24),
                      _buildSummaryCard(
                        context,
                        title: 'المصروفات',
                        amount: outcome?.abs() ?? 0,
                        icon: Icons.trending_down,
                        color: Colors.red.shade700,
                        animationDelay: 100,
                        iconBackgroundColor: Colors.red.withOpacity(0.1),
                        subtext: 'مجموع المبالغ المدفوعة',
                      ),
                      SizedBox(width: Sizes.width_24),
                      _buildSummaryCard(
                        context,
                        title: 'رصيد الصندوق',
                        amount: totalCash ?? 0,
                        icon: Icons.account_balance_wallet,
                        color: theme.primaryColor,
                        animationDelay: 200,
                        iconBackgroundColor:
                            theme.primaryColor.withOpacity(0.1),
                        subtext: 'التأثير على رصيد الصندوق',
                        isHighlighted: true,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: Sizes.height_32),

                // Transactions section
                Card(
                  elevation: Sizes.elevation_2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Card header
                      Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_24),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(Sizes.paddingAll_12),
                              decoration: BoxDecoration(
                                color: theme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(Sizes.radius_12),
                              ),
                              child: Icon(
                                Icons.receipt_long,
                                color: theme.primaryColor,
                                size: Sizes.iconSize_24,
                              ),
                            ),
                            SizedBox(width: Sizes.width_16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'سجل المعاملات',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  transactions.isEmpty
                                      ? 'لا توجد معاملات للفترة المحددة'
                                      : '${transactions.length} معاملة',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Transactions data
                      if (transactions.isEmpty)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: Sizes.vertical_60),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.receipt_long,
                                  size: Sizes.iconSize_80,
                                  color: Colors.grey[300],
                                ),
                                SizedBox(height: Sizes.height_24),
                                Text(
                                  'لا توجد معاملات للفترة المحددة',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                SizedBox(height: Sizes.height_12),
                                Text(
                                  'يمكنك تغيير الفترة الزمنية للبحث عن معاملات أخرى',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: EdgeInsets.fromLTRB(Sizes.paddingAll_24, 0, Sizes.paddingAll_24, Sizes.paddingAll_24),
                          child: _buildEnhancedTransactionTable(
                              context, transactions),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    required String subtext,
    Color? iconBackgroundColor,
    bool isHighlighted = false,
    int animationDelay = 0,
  }) {
    final theme = Theme.of(context);

    return Expanded(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: Opacity(
              opacity: value,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Sizes.radius_16),
                  color: isHighlighted ? color.withOpacity(0.1) : Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: isHighlighted
                          ? color.withOpacity(0.2)
                          : Colors.grey.withOpacity(0.1),
                      blurRadius: Sizes.blurRadius_12,
                      offset: Offset(0, Sizes.offset_4),
                    ),
                  ],
                  border: isHighlighted
                      ? Border.all(color: color.withOpacity(0.3), width: Sizes.size_1)
                      : null,
                ),
                padding: EdgeInsets.all(Sizes.paddingAll_24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(Sizes.paddingAll_12),
                          decoration: BoxDecoration(
                            color: iconBackgroundColor ??
                                Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(Sizes.radius_12),
                          ),
                          child: Icon(
                            icon,
                            color: color,
                            size: Sizes.iconSize_24,
                          ),
                        ),
                        Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: Sizes.paddingAll_12,
                            vertical: Sizes.paddingAll_6,
                          ),
                          decoration: BoxDecoration(
                            color: isHighlighted
                                ? color.withOpacity(0.2)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(Sizes.radius_30),
                          ),
                          child: Text(
                            title,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: isHighlighted ? color : Colors.grey[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    Text(
                      numberFormatter.format(amount),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isHighlighted ? color : Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: Sizes.height_8),
                    Text(
                      subtext,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEnhancedTransactionTable(
      BuildContext context, List<CashTransaction> transactions) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.grey.withOpacity(0.1),
          ),
          child: DataTable(
            headingRowColor: MaterialStateProperty.resolveWith(
              (states) => theme.primaryColor.withOpacity(0.05),
            ),
            dataRowMaxHeight: Sizes.height_64,
            dataRowMinHeight: Sizes.height_64,
            dividerThickness: Sizes.size_1,
            columnSpacing: Sizes.width_32,
            horizontalMargin: Sizes.width_16,
            headingRowHeight: Sizes.height_56,
            columns: [
              DataColumn(
                label: _buildColumnHeader(context, 'المبلغ'),
                numeric: true,
              ),
              DataColumn(
                label: _buildColumnHeader(context, 'التاريخ'),
              ),
              DataColumn(
                label: _buildColumnHeader(context, 'التفاصيل'),
              ),
              DataColumn(
                label: _buildColumnHeader(context, 'النوع'),
              ),
            ],
            rows: List<DataRow>.generate(
              transactions.length,
              (index) {
                final transaction = transactions[index];
                final String transactionDetail =
                    buildTransactionDetail(transaction);
                final String formattedDate =
                    dateFormatter.format(transaction.createdAt.toLocal());
                final String transactionType = getTransactionType(transaction);
                final bool isPositive = transaction.amount > 0;

                return DataRow(
                  color: MaterialStateProperty.resolveWith<Color?>(
                    (Set<MaterialState> states) {
                      if (states.contains(MaterialState.hovered)) {
                        return theme.primaryColor.withOpacity(0.05);
                      }
                      if (index.isEven) {
                        return Colors.grey.withOpacity(0.02);
                      }
                      return null;
                    },
                  ),
                  cells: [
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            isPositive
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: isPositive ? Colors.green[600] : Colors.red,
                            size: Sizes.iconSize_16,
                          ),
                          SizedBox(width: Sizes.width_8),
                          Text(
                            numberFormatter.format(transaction.amount),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color:
                                  isPositive ? Colors.green[600] : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Text(
                        formattedDate,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    DataCell(
                      Text(
                        transactionDetail,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_12,
                          vertical: Sizes.paddingAll_4,
                        ),
                        decoration: BoxDecoration(
                          color: _getTransactionTypeColor(transaction)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(Sizes.radius_30),
                        ),
                        child: Text(
                          transactionType,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: _getTransactionTypeColor(transaction),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColumnHeader(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.primaryColor,
        ),
      ),
    );
  }

  Color _getTransactionTypeColor(CashTransaction transaction) {
    if (transaction.expenseCategory != null) {
      return Colors.red;
    } else if (transaction.orderId != null) {
      return Colors.green[700]!;
    } else if (transaction.contactName != null) {
      return transaction.amount > 0 ? Colors.blue : Colors.amber[800]!;
    } else if (transaction.payableCheck != null ||
        transaction.receivableCheck != null) {
      return Colors.purple;
    } else {
      return Colors.grey[700]!;
    }
  }
}
