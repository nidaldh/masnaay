import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/utils/sizes.dart';

class ProductsSalesListItem extends StatelessWidget {
  final ProductSaleModel product;
  final int index;
  final Function(ProductSaleModel) calculateAveragePrice;
  final Function(num) formatCurrency;
  final Function(ProductSaleModel) onProductTap;

  const ProductsSalesListItem({
    super.key,
    required this.product,
    required this.index,
    required this.calculateAveragePrice,
    required this.formatCurrency,
    required this.onProductTap,
  });

  @override
  Widget build(BuildContext context) {
    final avgPrice = calculateAveragePrice(product);

    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onProductTap(product);
      },
      borderRadius: BorderRadius.circular(Sizes.radius_8),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.vertical_12,
          horizontal: Sizes.horizontal_16,
        ),
        color: index.isEven ? Colors.grey.withAlpha(30) : null,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                product.name,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                product.totalQuantity.toString(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                formatCurrency(avgPrice),
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.blue[800]),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                formatCurrency(product.totalSales),
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductsSalesListHeader extends StatelessWidget {
  final String sortedBy;
  final bool isSortedByQuantityAsc;
  final bool isSortedByTotalAsc;
  final bool isSortedByAvgPriceAsc;
  final VoidCallback onSortByQuantity;
  final VoidCallback onSortByTotal;
  final VoidCallback onSortByAvgPrice;

  const ProductsSalesListHeader({
    super.key,
    required this.sortedBy,
    required this.isSortedByQuantityAsc,
    required this.isSortedByTotalAsc,
    required this.isSortedByAvgPriceAsc,
    required this.onSortByQuantity,
    required this.onSortByTotal,
    required this.onSortByAvgPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withAlpha(10),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Sizes.radius_8),
          topRight: Radius.circular(Sizes.radius_8),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'product'.tr(),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader(
              context,
              'quantity'.tr(),
              sortedBy == 'quantity',
              isSortedByQuantityAsc,
              onSortByQuantity,
            ),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader(
              context,
              'averagePrice'.tr(),
              sortedBy == 'average',
              isSortedByAvgPriceAsc,
              onSortByAvgPrice,
            ),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader(
              context,
              'total'.tr(),
              sortedBy == 'total',
              isSortedByTotalAsc,
              onSortByTotal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortableHeader(
    BuildContext context,
    String title,
    bool isSortedByThisColumn,
    bool isAscending,
    VoidCallback onSort,
  ) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onSort();
      },
      borderRadius: BorderRadius.circular(Sizes.radius_4),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.vertical_8,
          horizontal: Sizes.paddingAll_4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: Sizes.width_4),
            if (isSortedByThisColumn)
              Icon(
                isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                size: Sizes.iconSize_10,
                color: Colors.blue[700],
              ),
          ],
        ),
      ),
    );
  }
}
