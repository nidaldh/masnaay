import 'package:flutter/material.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';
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
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: Sizes.paddingAll_15),
            child: Text(
              'ملخص الحساب',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              SizedBox(
                // width: 0.30 * MediaQuery.of(context).size.width,
                child: _buildFinancialCard(
                  title: 'الدخل',
                  amount: income ?? 0,
                  icon: Icons.trending_up,
                  color: Colors.green,
                  animationDelay: 0,
                ),
              ),
              SizedBox(
                // width: 0.30 * MediaQuery.of(context).size.width,
                child: _buildFinancialCard(
                  title: 'المصروفات',
                  amount: outcome?.abs() ?? 0,
                  icon: Icons.trending_down,
                  color: Colors.red,
                  animationDelay: 200,
                ),
              ),
              SizedBox(
                // width: 0.30 * MediaQuery.of(context).size.width,
                child: _buildFinancialCard(
                  title: 'رصيد الصندوق',
                  amount: totalCash ?? 0,
                  icon: Icons.account_balance_wallet,
                  color: theme.primaryColor,
                  animationDelay: 400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialCard({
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
                          isLarge ? Sizes.paddingAll_15 : Sizes.paddingAll_15,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          color: Colors.white,
                          size: isLarge ? 26 : 20,
                        ),
                        SizedBox(width: Sizes.width_12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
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
