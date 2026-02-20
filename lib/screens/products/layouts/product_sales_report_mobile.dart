import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/product/product_sales_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';

class ProductSalesReportMobileLayout extends StatelessWidget {
  final bool isLoading;
  final ProductSales? productSales;
  final DateTime startDate;
  final DateTime endDate;
  final String? productName;
  final Function(DateTime) onStartDateChanged;
  final Function(DateTime) onEndDateChanged;
  final Function(num) formatCurrency;

  const ProductSalesReportMobileLayout({
    super.key,
    required this.isLoading,
    required this.productSales,
    required this.startDate,
    required this.endDate,
    required this.productName,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: Sizes.height_16),
            Text(
              'loadingData'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
          ],
        ),
      );
    }

    if (productSales == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: Sizes.iconSize_48,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.5),
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              'reports.noSalesDataAvailable'.tr(),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (productName != null) ...[
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(Sizes.radius_12),
              ),
              child: Text(
                productName!,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          // Date selectors using DateDropdowns
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      DateDropdowns(
                        selectedDate: startDate,
                        onDateChanged: (date) {
                          if (date != null) {
                            onStartDateChanged(date);
                          }
                        },
                        title: 'startDate'.tr(),
                        yearsInPast: 5,
                        yearsInFuture: 0,
                      ),
                      SizedBox(width: Sizes.width_16),
                      DateDropdowns(
                        selectedDate: endDate,
                        onDateChanged: (date) {
                          if (date != null) {
                            onEndDateChanged(date);
                          }
                        },
                        title: 'endDate'.tr(),
                        yearsInPast: 5,
                        yearsInFuture: 0,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Summary section
          _buildSummarySection(context),
          _buildTableHeader(context),
          _buildSalesList(context),
        ],
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context) {
    final averagePrice = productSales!.totalQuantity > 0
        ? productSales!.totalSales / productSales!.totalQuantity
        : 0.0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_16)),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  context,
                  'totalSales'.tr(),
                  formatCurrency(productSales!.totalSales),
                  Theme.of(context).colorScheme.primary,
                ),
                _buildSummaryItem(
                  context,
                  'totalQuantity'.tr(),
                  productSales!.totalQuantity.toString(),
                  Theme.of(context).colorScheme.secondary,
                ),
                _buildSummaryItem(
                  context,
                  'averagePrice'.tr(),
                  formatCurrency(averagePrice),
                  Theme.of(context).colorScheme.tertiary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
      BuildContext context, String title, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      color: Theme.of(context).colorScheme.primary,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Row(
          children: [
            // Date column header
            Expanded(
              flex: 2,
              child: Text(
                'date'.tr(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            // Quantity column header
            Expanded(
              flex: 2,
              child: Text(
                'quantity'.tr(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            // Total column header
            Expanded(
              flex: 3,
              child: Text(
                'total'.tr(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesList(BuildContext context) {
    return Expanded(
      child: ListView.builder(
        shrinkWrap: true,
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: productSales!.sales.length,
        itemBuilder: (context, index) {
          final sale = productSales!.sales[index];
          return Container(
            decoration: BoxDecoration(
              color: index % 2 == 0
                  ? Theme.of(context).colorScheme.surface
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withValues(alpha: 0.1),
                  width: 0.5,
                ),
              ),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.horizontal_16,
              vertical: Sizes.vertical_8,
            ),
            child: Row(
              children: [
                // Date column
                Expanded(
                  flex: 2,
                  child: Text(
                    sale.date,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                // Quantity column
                Expanded(
                  flex: 2,
                  child: Text(
                    sale.quantity.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
                // Total column
                Expanded(
                  flex: 3,
                  child: Text(
                    formatCurrency(sale.totalSales),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
