import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/models/dashboard_model.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class DesktopDashboardView extends StatelessWidget {
  final DashboardModel? dashboardData;
  final StoreModel storeModel;
  final Animation<double> fadeInAnimation;
  final Function() onRefresh;

  const DesktopDashboardView({
    Key? key,
    required this.dashboardData,
    required this.storeModel,
    required this.fadeInAnimation,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dataList = _getDataList();

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: dataList.isEmpty
          ? _buildEmptyState(context)
          : AnimationLimiter(
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_24),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: _buildHeader(context),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.only(top: Sizes.height_24),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: Sizes.width_20,
                          mainAxisSpacing: Sizes.height_20,
                          childAspectRatio: 1.4,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = dataList[index];
                            return AnimationConfiguration.staggeredGrid(
                              position: index,
                              duration:
                                  Duration(milliseconds: 400 + (index * 100)),
                              columnCount: 3,
                              child: ScaleAnimation(
                                scale: 0.9,
                                child: FadeInAnimation(
                                  child: _buildDataCard(
                                    context: context,
                                    title: item['title'] as String,
                                    amount: item['amount'] as num,
                                    color: item['color'] as Color,
                                    icon: item['icon'] as IconData,
                                    subtitle: item['subtitle'] as String?,
                                  ),
                                ),
                              ),
                            );
                          },
                          childCount: dataList.length,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        gradient: LinearGradient(
          colors: [
            Colors.blueGrey.shade800,
            Colors.blueGrey.shade700,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.dashboard,
                color: Colors.white.withOpacity(0.9),
                size: Sizes.iconSize_30,
              ),
              SizedBox(width: Sizes.width_16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التقرير الشامل',
                      style: TextStyle(
                        fontSize: Sizes.textSize_24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: Sizes.height_4),
                    FadeTransition(
                      opacity: fadeInAnimation,
                      child: Text(
                        'تحليل مالي شامل لأداء الأعمال',
                        style: TextStyle(
                          fontSize: Sizes.textSize_14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('تحديث البيانات'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_16,
                    vertical: Sizes.paddingAll_12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics_outlined,
            size: Sizes.iconSize_100,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: Sizes.height_24),
          Text(
            'لا توجد بيانات للعرض',
            style: TextStyle(
              fontSize: Sizes.textSize_24,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: Sizes.height_12),
          Text(
            'اسحب للأسفل لتحديث البيانات',
            style: TextStyle(
              fontSize: Sizes.textSize_16,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: Sizes.height_32),
          ElevatedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('تحديث البيانات'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.horizontal_16,
                vertical: Sizes.vertical_12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getDataList() {
    final items = <Map<String, dynamic>>[];

    // Only add cash balance if cash transactions are enabled
    if (storeModel.enableCashTransactions) {
      items.add({
        'title': 'رصيد الصندوق',
        'subtitle': 'إجمالي الرصيد النقدي المتاح',
        'amount': dashboardData?.totalCash ?? 0,
        'color': Colors.blue.shade700,
        'icon': Icons.account_balance_wallet,
      });
    }

    // Only add customer debts if customers are enabled
    if (storeModel.enableCustomers) {
      items.add({
        'title': 'مجموع ديون الزبائن',
        'subtitle': 'المبالغ المستحقة من الزبائن',
        'amount': dashboardData?.totalCustomerDebt ?? 0,
        'color': Colors.orange.shade700,
        'icon': Icons.people_alt,
      });
    }

    // Only add vendor debts if vendors are enabled
    if (storeModel.enableVendors) {
      items.add({
        'title': 'مجموع ديون الموردين',
        'subtitle': 'المبالغ المستحقة للموردين',
        'amount': dashboardData?.totalVendorDebt ?? 0,
        'color': Colors.red.shade700,
        'icon': Icons.store,
      });
    }

    // Only add checks if checks are enabled
    if (storeModel.enableChecks) {
      items.add({
        'title': 'الشيكات الصادرة غير المصروفة',
        'subtitle': 'إجمالي قيمة الشيكات المُصدرة',
        'amount': dashboardData?.totalPayableChecks ?? 0,
        'color': Colors.green.shade700,
        'icon': Icons.payment,
      });

      items.add({
        'title': 'الشيكات الواردة غير المصروفة',
        'subtitle': 'إجمالي قيمة الشيكات الواردة',
        'amount': dashboardData?.totalReceivableChecks ?? 0,
        'color': Colors.purple.shade700,
        'icon': Icons.receipt_long,
      });
    }

    // Only add expenses if expenses are enabled
    if (storeModel.enableExpenses) {
      items.add({
        'title': 'المصاريف غير المدفوعة',
        'subtitle': 'إجمالي المصاريف المستحقة',
        'amount': dashboardData?.totalUnpaidExpenses ?? 0,
        'color': Colors.brown.shade700,
        'icon': Icons.money_off,
      });
    }

    return items.where((item) => (item['amount'] as num) != 0).toList();
  }

  Widget _buildDataCard({
    required BuildContext context,
    required String title,
    required num amount,
    required Color color,
    required IconData icon,
    String? subtitle,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        onTap: () {
          // Navigate to detail page if needed
        },
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Sizes.radius_15),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: Sizes.blurRadius_10,
                offset: Offset(0, Sizes.offset_2),
              ),
            ],
            border: Border.all(
              color: color.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildIconContainer(icon, color),
                    SizedBox(width: Sizes.width_16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: Sizes.textSize_18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null)
                            Padding(
                              padding: EdgeInsets.only(top: Sizes.paddingAll_4),
                              child: Text(
                                subtitle,
                                style: TextStyle(
                                  fontSize: Sizes.textSize_14,
                                  color: Colors.black54,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FadeTransition(
                      opacity: fadeInAnimation,
                      child: Text(
                        numberFormatter.format(amount),
                        style: TextStyle(
                          fontSize: Sizes.textSize_24,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(Sizes.paddingAll_8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(Sizes.radius_8),
                      ),
                      child: Icon(
                        Icons.arrow_forward,
                        size: Sizes.iconSize_18,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconContainer(IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.05),
            blurRadius: Sizes.blurRadius_5,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(
        icon,
        color: color,
        size: Sizes.iconSize_30,
      ),
    );
  }
}
