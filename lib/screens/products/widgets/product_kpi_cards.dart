import 'package:flutter/material.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductKpiCards extends StatelessWidget {
  final int totalQuantity;
  final num totalSales;
  final num estimatedProfit;
  final VoidCallback? onTap;

  const ProductKpiCards({
    super.key,
    required this.totalQuantity,
    required this.totalSales,
    required this.estimatedProfit,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isCompact = constraints.maxWidth < 600;
      return Wrap(
        spacing: Sizes.p16,
        runSpacing: Sizes.p16,
        children: [
          _buildKpiCard(
            context,
            'إجمالي الكمية المباعة',
            totalQuantity.toString(),
            Icons.inventory_2_rounded,
            Colors.blue,
            isCompact: isCompact,
          ),
          _buildKpiCard(
            context,
            'إجمالي الإيرادات',
            numberFormatter.format(totalSales),
            Icons.payments_rounded,
            Colors.green,
            isCompact: isCompact,
          ),
          _buildKpiCard(
            context,
            'الأرباح التقديرية',
            numberFormatter.format(estimatedProfit),
            Icons.trending_up_rounded,
            Colors.orange,
            isCompact: isCompact,
          ),
        ],
      );
    });
  }

  Widget _buildKpiCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color, {
    required bool isCompact,
  }) {
    return Container(
      width: isCompact ? null : 180,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(6.r),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(height: 12.r),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[700],
                  fontFamily: 'Cairo',
                  fontSize: 10,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2.r),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontFamily: 'Cairo',
                ),
          ),
        ],
      ),
    );
  }
}
