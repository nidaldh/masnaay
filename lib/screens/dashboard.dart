import 'package:flutter/material.dart';
import 'package:mahaly/models/dashboard_model.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/utils/user_manager.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  bool isLoading = true;
  bool isError = false;
  String errorMessage = '';
  DashboardModel? dashboardData;
  late AnimationController _controller;
  Animation<double> _fadeInAnimation = kAlwaysCompleteAnimation;
  late StoreModel storeModel;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeInAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    fetchDashboardData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> fetchDashboardData() async {
    setState(() {
      isLoading = true;
      isError = false;
    });

    try {
      final response = await ApiClient.get('/api/v1/dashboard');
      if (response.statusCode == 200) {
        setState(() {
          dashboardData = DashboardModel.fromJson(response.data);
          isLoading = false;
        });
        _controller.forward();
      } else {
        throw Exception('Failed to load dashboard data');
      }
    } catch (e, s) {
      setState(() {
        isLoading = false;
        isError = true;
        errorMessage = 'حدث خطأ أثناء تحميل البيانات';
      });
      debugPrint('$e\n$s');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'التقرير الشامل',
      paddingTop: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: isLoading ? null : fetchDashboardData,
          tooltip: 'تحديث البيانات',
        ),
      ],
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return _buildLoadingShimmer();
    }

    if (isError) {
      return _buildErrorView();
    }

    if (dashboardData == null) {
      return const Center(
        child: Text(
          'لا توجد بيانات متاحة',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: fetchDashboardData,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return constraints.maxWidth > 600
              ? _buildGridView()
              : _buildListView();
        },
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 60,
          ),
          const SizedBox(height: 16),
          Text(
            errorMessage,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: fetchDashboardData,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: ListView.separated(
        itemCount: 6,
        separatorBuilder: (_, __) => SizedBox(height: Sizes.height_8),
        itemBuilder: (_, index) => _buildShimmerCard(),
      ),
    );
  }

  Widget _buildShimmerCard() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: Sizes.width_8),
                Container(
                  width: 120,
                  height: 20,
                  color: Colors.white,
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: 150,
              height: 25,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView() {
    final dataList = _getDataList();

    return AnimationLimiter(
      child: ListView.separated(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: dataList.length,
        separatorBuilder: (context, index) => SizedBox(height: Sizes.height_8),
        itemBuilder: (context, index) {
          final item = dataList[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _buildDataCard(
                  title: item['title'] as String,
                  amount: item['amount'] as num,
                  color: item['color'] as Color,
                  icon: item['icon'] as IconData,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGridView() {
    final dataList = _getDataList();

    return AnimationLimiter(
      child: GridView.builder(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.5,
        ),
        itemCount: dataList.length,
        itemBuilder: (context, index) {
          final item = dataList[index];
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 375),
            columnCount: 2,
            child: ScaleAnimation(
              child: FadeInAnimation(
                child: _buildDataCard(
                  title: item['title'] as String,
                  amount: item['amount'] as num,
                  color: item['color'] as Color,
                  icon: item['icon'] as IconData,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Map<String, dynamic>> _getDataList() {
    // Get store model from provider
    storeModel = UserManager.store!;

    final items = <Map<String, dynamic>>[];

    // Only add cash balance if cash transactions are enabled
    if (storeModel.enableCashTransactions) {
      items.add({
        'title': 'رصيد الصندوق',
        'amount': dashboardData?.totalCash ?? 0,
        'color': Colors.blue,
        'icon': Icons.account_balance_wallet,
      });
    }

    // Only add customer debts if customers are enabled
    if (storeModel.enableCustomers) {
      items.add({
        'title': 'مجموع ديون الزبائن',
        'amount': dashboardData?.totalCustomerDebt ?? 0,
        'color': Colors.orange,
        'icon': Icons.people_alt,
      });
    }

    // Only add vendor debts if vendors are enabled
    if (storeModel.enableVendors) {
      items.add({
        'title': 'مجموع ديون الموردين',
        'amount': dashboardData?.totalVendorDebt ?? 0,
        'color': Colors.red,
        'icon': Icons.store,
      });
    }

    // Only add checks if checks are enabled
    if (storeModel.enableChecks) {
      items.add({
        'title': 'مجموع الشيكات الصادرة غير المصروفة',
        'amount': dashboardData?.totalPayableChecks ?? 0,
        'color': Colors.green,
        'icon': Icons.payment,
      });

      items.add({
        'title': 'مجموع الشيكات الواردة غير المصروفة',
        'amount': dashboardData?.totalReceivableChecks ?? 0,
        'color': Colors.purple,
        'icon': Icons.receipt_long,
      });
    }

    // Only add expenses if expenses are enabled
    if (storeModel.enableExpenses) {
      items.add({
        'title': 'مجموع المصاريف غير المدفوعة',
        'amount': dashboardData?.totalUnpaidExpenses ?? 0,
        'color': Colors.brown,
        'icon': Icons.money_off,
      });
    }

    return items.where((item) => item['amount'] != null).toList();
  }

  Widget _buildDataCard({
    required String title,
    required num amount,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      elevation: Sizes.elevation_3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.2),
                color.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                // Could navigate to detailed view
              },
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: Column(
                  mainAxisSize: MainAxisSize.min, // Add this line
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Hero(
                          tag: 'icon_$title',
                          child: CircleAvatar(
                            backgroundColor: color.withOpacity(0.8),
                            child: Icon(icon,
                                color: Colors.white, size: Sizes.iconSize_20),
                          ),
                        ),
                        SizedBox(width: Sizes.width_12),
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: color.withOpacity(0.8),
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16), // Replace Spacer with fixed height
                    FadeTransition(
                      opacity: _fadeInAnimation,
                      child: Text(
                        numberFormatter.format(amount),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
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
  }
}
