import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/models/dashboard_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/sizes.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool isLoading = true;
  DashboardModel? dashboardData;

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    setState(() => isLoading = true);
    try {
      final response = await ApiService().getRequest('/api/v1/dashboard');
      if (response.statusCode == 200) {
        setState(() {
          dashboardData = DashboardModel.fromJson(response.data);
        });
      }
    } catch (e, s) {
      debugPrint('$e\n$s');
    } finally {
      setState(() => isLoading = false);
    }
  }

  String formatCurrency(num value) {
    final formatter = NumberFormat.currency(
      locale: 'he_IL',
      symbol: '₪',
      decimalDigits: 2,
    );
    return formatter.format(value);
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'التقرير الشامل',
      paddingTop: false,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : dashboardData == null
          ? const Center(child: Text('فشل في تحميل البيانات'))
          : _buildListView(),
    );
  }

  Widget _buildListView() {
    final dataList = [
      {
        'title': 'رصيد الصندوق ',
        'amount': dashboardData?.totalCash,
        'color': Colors.blue,
        'icon': Icons.account_balance_wallet,
      },
      {
        'title': 'إجمالي ديون الزبائن',
        'amount': dashboardData?.totalCustomerDebt,
        'color': Colors.orange,
        'icon': Icons.people_alt,
      },
      {
        'title': 'إجمالي ديون الموردين',
        'amount': dashboardData?.totalVendorDebt,
        'color': Colors.red,
        'icon': Icons.store,
      },
      {
        'title': 'إجمالي الشيكات الصادرة غير المصروفة',
        'amount': dashboardData?.totalPayableChecks,
        'color': Colors.green,
        'icon': Icons.payment,
      },
      {
        'title': 'إجمالي الشيكات الواردة غير المصروفة',
        'amount': dashboardData?.totalReceivableChecks,
        'color': Colors.purple,
        'icon': Icons.receipt_long,
      },
      {
        'title': 'إجمالي المصاريف غير المدفوعة',
        'amount': dashboardData?.totalUnpaidExpenses,
        'color': Colors.brown,
        'icon': Icons.money_off,
      },
    ];

    final validData = dataList.where((item) => item['amount'] != null).toList();

    return ListView.separated(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: validData.length,
      separatorBuilder: (context, index) => SizedBox(height: Sizes.height_5),
      itemBuilder: (context, index) {
        final item = validData[index];
        return _buildDataCard(
          title: item['title'] as String,
          amount: item['amount'] as num,
          color: item['color'] as Color,
          icon: item['icon'] as IconData,
        );
      },
    );
  }

  Widget _buildDataCard({
    required String title,
    required num amount,
    required Color color,
    required IconData icon,
  }) {
    final cardGradient = LinearGradient(
      colors: [
        color.withOpacity(0.4),
        color.withOpacity(0.2),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      elevation: Sizes.elevation_3,
      child: Container(
        decoration: BoxDecoration(
          gradient: cardGradient,
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withOpacity(0.7),
                    child: Icon(icon, color: Colors.white),
                  ),
                  SizedBox(width: Sizes.size_8),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_16),
              Text(
                formatCurrency(amount),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}