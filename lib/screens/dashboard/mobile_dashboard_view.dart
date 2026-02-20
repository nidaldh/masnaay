import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/models/dashboard_model.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class MobileDashboardView extends StatelessWidget {
  final DashboardModel? dashboardData;
  final StoreModel storeModel;
  final Animation<double> fadeInAnimation;
  final Function() onRefresh;

  const MobileDashboardView({
    Key? key,
    required this.dashboardData,
    required this.storeModel,
    required this.fadeInAnimation,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dataList = _getDataList();
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: dataList.isEmpty 
          ? _buildEmptyState(context)
          : AnimationLimiter(
              child: ListView.builder(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: dataList.length,
                itemBuilder: (context, index) {
                  final item = dataList[index];
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 500),
                    child: SlideAnimation(
                      horizontalOffset: 50.0,
                      child: FadeInAnimation(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: Sizes.height_16),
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
                    ),
                  );
                },
              ),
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
            size: Sizes.iconSize_80,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: Sizes.height_20),
          Text(
            'لا توجد بيانات للعرض',
            style: TextStyle(
              fontSize: Sizes.textSize_18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: Sizes.height_10),
          Text(
            'اسحب للأسفل لتحديث البيانات',
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              color: Colors.grey.shade600,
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
    return Card(
      margin: EdgeInsets.zero,
      elevation: Sizes.elevation_3,
      shadowColor: color.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        onTap: () {
          // Navigate to detail page if needed
        },
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Sizes.radius_15),
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.1),
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Row(
              children: [
                _buildIconContainer(icon, color),
                SizedBox(width: Sizes.width_16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: Sizes.textSize_16,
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
                              fontSize: Sizes.textSize_12,
                              color: Colors.black54,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      SizedBox(height: Sizes.height_8),
                      FadeTransition(
                        opacity: fadeInAnimation,
                        child: Text(
                          numberFormatter.format(amount),
                          style: TextStyle(
                            fontSize: Sizes.textSize_18,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: Sizes.iconSize_16,
                  color: color.withOpacity(0.7),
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
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: Sizes.blurRadius_10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(
        icon,
        color: color,
        size: Sizes.iconSize_26,
      ),
    );
  }
}
