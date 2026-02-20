import 'package:flutter/material.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';

class MobileCashLayout extends StatelessWidget {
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

  const MobileCashLayout({
    Key? key,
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
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: Sizes.size_50,
              width: Sizes.size_50,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
              ),
            ),
            SizedBox(height: Sizes.height_16),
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
          margin: EdgeInsets.all(Sizes.paddingAll_16),
          padding: EdgeInsets.all(Sizes.paddingAll_20),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(Sizes.radius_12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline,
                  color: Colors.red, size: Sizes.iconSize_60),
              SizedBox(height: Sizes.height_12),
              Text(
                errorMessage!,
                style: theme.textTheme.titleMedium?.copyWith(color: Colors.red),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: Sizes.height_20),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_16,
                    vertical: Sizes.paddingAll_12,
                  ),
                ),
                onPressed: onRefresh,
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFinancialCardMobile(
              context: context,
              title: 'الدخل',
              amount: income ?? 0,
              icon: Icons.trending_up,
              color: Colors.green,
              subtitle: 'إجمالي المبالغ المستلمة',
            ),
            SizedBox(height: Sizes.height_12),

            _buildFinancialCardMobile(
              context: context,
              title: 'المصروفات',
              amount: outcome?.abs() ?? 0,
              icon: Icons.trending_down,
              color: Colors.red,
              subtitle: 'إجمالي المبالغ المدفوعة',
            ),
            SizedBox(height: Sizes.height_12),

            _buildFinancialCardMobile(
              context: context,
              title: 'رصيد الصندوق',
              amount: totalCash ?? 0,
              icon: Icons.account_balance_wallet,
              color: theme.primaryColor,
              subtitle: 'التأثير على رصيد الصندوق',
              isHighlighted: true,
            ),
            SizedBox(height: Sizes.height_20),

            // Filter section
            Card(
              elevation: Sizes.elevation_3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_12),
              ),
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(Sizes.paddingAll_10),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                          child: Icon(
                            Icons.filter_alt,
                            color: theme.primaryColor,
                            size: Sizes.iconSize_20,
                          ),
                        ),
                        SizedBox(width: Sizes.width_12),
                        Text(
                          'تصفية النتائج',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Sizes.height_16),
                    Row(
                      children: [
                        Expanded(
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
                        SizedBox(width: Sizes.width_8),
                        Expanded(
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
                      ],
                    ),
                    SizedBox(height: Sizes.height_16),
                    Center(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('تحديث'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, Sizes.height_50),
                          elevation: Sizes.elevation_3,
                          padding: EdgeInsets.symmetric(
                            vertical: Sizes.paddingAll_12,
                          ),
                        ),
                        onPressed: onRefresh,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: Sizes.height_20),

            // Transactions section
            transactions.isEmpty
                ? _buildEmptyTransactionsView(context)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_8,
                          vertical: Sizes.paddingAll_4,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.receipt_long,
                              color: theme.primaryColor,
                              size: Sizes.iconSize_20,
                            ),
                            SizedBox(width: Sizes.width_8),
                            Text(
                              'معاملات الكاشير',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: Sizes.width_8),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: Sizes.paddingAll_8,
                                vertical: Sizes.paddingAll_4,
                              ),
                              decoration: BoxDecoration(
                                color: theme.primaryColor.withOpacity(0.1),
                                borderRadius:
                                    BorderRadius.circular(Sizes.radius_30),
                              ),
                              child: Text(
                                '${transactions.length}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: Sizes.height_12),
                      _buildMobileTransactionsList(context, transactions),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTransactionsView(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: Sizes.iconSize_60,
              color: Colors.grey[300],
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              'لا توجد معاملات للفترة المحددة',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_8),
            Text(
              'حاول تغيير فترة البحث أو تحديث البيانات',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialCardMobile({
    required BuildContext context,
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    required String subtitle,
    bool isHighlighted = false,
  }) {
    final theme = Theme.of(context);

    return Card(
      elevation: isHighlighted ? Sizes.elevation_4 : Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: isHighlighted
            ? BorderSide(color: color.withOpacity(0.3), width: Sizes.size_1)
            : BorderSide.none,
      ),
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          gradient: isHighlighted
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withOpacity(0.1),
                    color.withOpacity(0.05),
                  ],
                )
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
              child: Icon(
                icon,
                color: color,
                size: Sizes.iconSize_24,
              ),
            ),
            SizedBox(width: Sizes.width_16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isHighlighted ? color : Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: Sizes.height_2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              numberFormatter.format(amount),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: Sizes.textSize_18,
                color: isHighlighted ? color : Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileTransactionsList(
      BuildContext context, List<CashTransaction> transactions) {
    final theme = Theme.of(context);

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        final String transactionDetail = buildTransactionDetail(transaction);
        final String formattedDate =
            dateFormatter.format(transaction.createdAt.toLocal());
        final bool isPositive = transaction.amount > 0;

        return Card(
          margin: EdgeInsets.only(bottom: Sizes.paddingAll_8),
          elevation: Sizes.elevation_1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
            onTap: () {
              // Could implement transaction details view
            },
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Transaction type badge
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_8,
                          vertical: Sizes.paddingAll_4,
                        ),
                        decoration: BoxDecoration(
                          color: _getTransactionTypeColor(transaction)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(Sizes.radius_30),
                        ),
                        child: Text(
                          getTransactionType(transaction),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: _getTransactionTypeColor(transaction),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Date
                      Text(
                        formattedDate,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Sizes.height_12),
                  // Transaction details
                  Text(
                    transactionDetail,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: Sizes.height_12),
                  // Amount
                  Row(
                    children: [
                      Icon(
                        isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                        color: isPositive ? Colors.green[600] : Colors.red,
                        size: Sizes.iconSize_16,
                      ),
                      SizedBox(width: Sizes.width_8),
                      Text(
                        numberFormatter.format(transaction.amount),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: isPositive ? Colors.green[600] : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
