import 'package:flutter/material.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

/// Shared model for cash transactions
class CashTransaction {
  final dynamic id;
  final double amount;
  final DateTime createdAt;
  final String? expenseCategory;
  final String? contactName;
  final dynamic orderId;
  final dynamic payableCheck;
  final dynamic receivableCheck;

  CashTransaction({
    required this.id,
    required this.amount,
    required this.createdAt,
    this.expenseCategory,
    this.contactName,
    this.orderId,
    this.payableCheck,
    this.receivableCheck,
  });

  factory CashTransaction.fromJson(Map<String, dynamic> json) {
    return CashTransaction(
      id: json['id'],
      amount: (json['amount'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      expenseCategory: json['expense_category'] as String?,
      contactName: json['contact_name'] as String?,
      orderId: json['order_id'],
      payableCheck: json['payable_check'],
      receivableCheck: json['receivable_check'],
    );
  }
}

/// Builds a stylish financial card for displaying monetary information
Widget buildFinancialCard({
  required String title,
  required double amount,
  required IconData icon,
  required Color color,
  bool isLarge = false,
  int animationDelay = 0,
}) {
  return TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0.0, end: 1.0),
    duration: Duration(milliseconds: 500),
    curve: Curves.easeOutCubic,
    builder: (context, value, child) {
      return Transform.scale(
        scale: value,
        child: Opacity(
          opacity: value,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.8),
                  color.withOpacity(0.5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(Sizes.radius_10),
                onTap: () {},
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_15,
                    vertical:
                        isLarge ? Sizes.paddingAll_20 : Sizes.paddingAll_15,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        color: Colors.white,
                        size: isLarge ? 28 : 20,
                      ),
                      SizedBox(width: Sizes.width_12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: isLarge ? 16 : 14,
                              ),
                            ),
                            SizedBox(height: isLarge ? 8 : 4),
                            Text(
                              numberFormatter.format(amount),
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: isLarge ? 22 : 18,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Creates a styled dropdown form field
DropdownButtonFormField<T> buildDropdown<T>({
  required String label,
  required List<T> items,
  required T? value,
  required void Function(T?) onChanged,
  required String? Function(T?) validator,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Sizes.radius_10),
    borderSide: const BorderSide(color: Colors.blue, width: 1.0),
  );

  final errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Sizes.radius_10),
    borderSide: const BorderSide(color: Colors.red, width: 1.0),
  );

  return DropdownButtonFormField<T>(
    decoration: InputDecoration(
      labelText: label,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: Colors.blue, width: 2.0),
      ),
      errorBorder: errorBorder,
      focusedErrorBorder: errorBorder.copyWith(
        borderSide: const BorderSide(color: Colors.red, width: 2.0),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
    ),
    items: items
        .map(
          (item) => DropdownMenuItem<T>(
            value: item,
            child: Text(item.toString()),
          ),
        )
        .toList(),
    value: value,
    onChanged: onChanged,
    validator: validator,
  );
}

/// Builds the transaction data table for desktop layout
Widget buildTransactionTable(
    BuildContext context, List<CashTransaction> transactions) {
  final theme = Theme.of(context);

  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTableTheme(
      data: DataTableThemeData(
        headingRowColor: MaterialStateProperty.resolveWith(
          (states) => theme.colorScheme.primary.withOpacity(0.1),
        ),
        headingTextStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
        dataRowMinHeight: 56,
        dataRowMaxHeight: 56,
        columnSpacing: 32,
      ),
      child: DataTable(
        columns: const [
          DataColumn(label: Text('المبلغ')),
          DataColumn(label: Text('التاريخ')),
          DataColumn(label: Text('التفاصيل')),
          DataColumn(label: Text('النوع')),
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

            return DataRow(
              color: MaterialStateProperty.resolveWith<Color?>(
                (Set<MaterialState> states) {
                  if (index.isEven) {
                    return theme.colorScheme.surface.withOpacity(0.05);
                  }
                  return null;
                },
              ),
              cells: [
                DataCell(
                  Text(
                    numberFormatter.format(transaction.amount),
                    style: TextStyle(
                      color: transaction.amount > 0
                          ? Colors.green[600]
                          : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                DataCell(Text(formattedDate)),
                DataCell(Text(transactionDetail)),
                DataCell(Text(transactionType)),
              ],
            );
          },
        ),
      ),
    ),
  );
}

/// Helper function to generate a list of years
List<int> generateYears(int startYear, int endYear) {
  return List.generate(
    (endYear - startYear + 1),
    (index) => endYear - index,
  );
}

/// Builds transaction detail string
String buildTransactionDetail(CashTransaction transaction) {
  if (transaction.expenseCategory != null) {
    return 'دفع ل ${transaction.expenseCategory}';
  } else if (transaction.contactName != null) {
    if (transaction.amount > 0) {
      return 'نقد من ${transaction.contactName}';
    }
    return 'دفع ل ${transaction.contactName}';
  } else if (transaction.orderId != null) {
    return 'نقد من الطلبية رقم ${transaction.orderId}';
  } else if (transaction.payableCheck != null) {
    return 'تسديد شيك رقم ${transaction.payableCheck}';
  } else if (transaction.receivableCheck != null) {
    return 'صرف شيك رقم ${transaction.receivableCheck}';
  } else {
    return 'معاملة نقدية عامة';
  }
}

/// Gets transaction type as a string
String getTransactionType(CashTransaction transaction) {
  if (transaction.expenseCategory != null) {
    return 'مصروف';
  } else if (transaction.contactName != null) {
    return transaction.amount > 0 ? 'دفعة واردة' : 'دفعة صادرة';
  } else if (transaction.orderId != null) {
    return 'مبيعات';
  } else if (transaction.payableCheck != null ||
      transaction.receivableCheck != null) {
    return 'شيك';
  } else {
    return 'نقد';
  }
}
