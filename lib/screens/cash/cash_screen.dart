import 'package:flutter/material.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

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
    try {
      final response = await ApiService().getRequest(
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'تقرير الكاشير',
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildTotalCashCard(theme),
                      filterWidget(),
                      SizedBox(height: Sizes.height_10),
                      transactions.isEmpty
                          ? Center(
                              child: Text(
                                'لا توجد معاملات في الوقت الحالي.',
                                style: theme.textTheme.titleMedium,
                              ),
                            )
                          : _buildTransactionTable(theme),
                    ],
                  ),
                ),
    );
  }

  DropdownButtonFormField<T> _buildDropdown<T>({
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

  List<int> _generateYears(int startYear, int endYear) {
    return List.generate(
      (endYear - startYear + 1),
      (index) => endYear - index,
    );
  }

  Widget filterWidget() {
    final years = _generateYears(2024, DateTime.now().year);
    final months = List.generate(12, (index) => index + 1);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: _buildDropdown<int>(
              label: 'السنة',
              items: years,
              value: selectedYear,
              onChanged: (value) {
                setState(() {
                  selectedYear = value;
                });
              },
              validator: (value) {
                if (value == null) return 'الرجاء اختيار السنة';
                return null;
              },
            ),
          ),
          SizedBox(width: Sizes.width_8),
          Expanded(
            child: _buildDropdown<int>(
              label: 'الشهر',
              items: months,
              value: selectedMonth,
              onChanged: (value) {
                setState(() {
                  selectedMonth = value;
                });
              },
              validator: (value) {
                if (value == null) return 'الرجاء اختيار الشهر';
                return null;
              },
            ),
          ),
          //refresh icon
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              _fetchCashInfo();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard({
    required ThemeData theme,
    required String title,
    required double amount,
    required IconData icon,
  }) {
    return Card(
      elevation: Sizes.elevation_4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      color: theme.primaryColor,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_8),
        child: Tooltip(
          message: title,
          waitDuration: Duration.zero,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: Sizes.iconSize_20,
              ),
              Text(
                numberFormatter.format(amount),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: Sizes.textSize_16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTotalCashCard(ThemeData theme) {
    return Flex(
      direction: Axis.vertical,
      children: [
        Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (income != null)
              _buildBalanceCard(
                theme: theme,
                title: 'إجمالي الدخل',
                amount: income!,
                icon: Icons.trending_up,
              ),
            if (outcome != null)
              _buildBalanceCard(
                theme: theme,
                title: 'إجمالي المصروفات',
                amount: outcome!,
                icon: Icons.trending_down,
              ),
          ],
        ),
        if (totalCash != null)
          _buildBalanceCard(
            theme: theme,
            title: 'إجمالي الرصيد النقدي',
            amount: totalCash!,
            icon: Icons.account_balance_wallet,
          ),
      ],
    );
  }

  Widget _buildTransactionTable(ThemeData theme) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTableTheme(
        data: DataTableThemeData(
          headingRowColor:
              WidgetStateProperty.resolveWith((states) => Colors.grey[200]!),
          headingTextStyle: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        child: DataTable(
          columns: const [
            DataColumn(label: Text('المبلغ')),
            DataColumn(label: Text('التاريخ')),
            DataColumn(label: Text('التفاصيل')),
          ],
          rows: List<DataRow>.generate(
            transactions.length,
            (index) {
              final transaction = transactions[index];
              final String transactionDetail =
                  _buildTransactionDetail(transaction);
              final String formattedDate =
                  dateFormatter.format(transaction.createdAt.toLocal());

              return DataRow(
                color: WidgetStateProperty.resolveWith<Color?>(
                  (Set<WidgetState> states) {
                    if (index.isEven) {
                      return Colors.grey[200];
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
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  DataCell(Text(formattedDate)),
                  DataCell(Text(transactionDetail)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String _buildTransactionDetail(CashTransaction transaction) {
    if (transaction.customerName != null) {
      return 'نقد من  ${transaction.customerName}';
    } else if (transaction.expenseCategory != null) {
      return 'دفع ل ${transaction.expenseCategory}';
    } else if (transaction.vendorName != null) {
      return 'دفع ل   ${transaction.vendorName}';
    } else if (transaction.orderId != null) {
      return 'نقد من الطلبية رقم  ${transaction.orderId}';
    } else if (transaction.payableCheck != null) {
      return 'تسديد شيك رقم  ${transaction.payableCheck}';
    } else if (transaction.receivableCheck != null) {
      return 'صرف شيك رقم  ${transaction.receivableCheck}';
    } else {
      return 'معاملة نقدية عامة';
    }
  }
}

class CashTransaction {
  final dynamic id;
  final double amount;
  final DateTime createdAt;
  final String? expenseCategory;
  final String? vendorName;
  final String? customerName;
  final dynamic orderId;
  final dynamic payableCheck;
  final dynamic receivableCheck;

  CashTransaction({
    required this.id,
    required this.amount,
    required this.createdAt,
    this.expenseCategory,
    this.vendorName,
    this.customerName,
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
      vendorName: json['vendor_name'] as String?,
      customerName: json['customer_name'] as String?,
      orderId: json['order_id'],
      payableCheck: json['payable_check'],
      receivableCheck: json['receivable_check'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'created_at': createdAt.toIso8601String(),
      'expense_category': expenseCategory,
      'vendor_name': vendorName,
      'customer_name': customerName,
      'order_id': orderId,
    };
  }
}
