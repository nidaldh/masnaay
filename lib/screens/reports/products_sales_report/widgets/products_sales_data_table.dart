import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/models/product/product_sales_summary_model.dart';
import 'package:mahaly/utils/sizes.dart';

class ProductsSalesDataTable extends StatelessWidget {
  final List<ProductSaleModel> products;
  final String sortedBy;
  final bool isSortedByQuantityAsc;
  final bool isSortedByTotalAsc;
  final bool isSortedByAvgPriceAsc;
  final Set<String> selectedProductIds;
  final Function(ProductSaleModel) calculateAveragePrice;
  final Function(num) formatCurrency;
  final Function(ProductSaleModel) onProductTap;
  final VoidCallback onSortByQuantity;
  final VoidCallback onSortByTotal;
  final VoidCallback onSortByAvgPrice;
  final Function(String) onToggleProductSelection;
  final VoidCallback onSelectAllProducts;

  const ProductsSalesDataTable({
    super.key,
    required this.products,
    required this.sortedBy,
    required this.isSortedByQuantityAsc,
    required this.isSortedByTotalAsc,
    required this.isSortedByAvgPriceAsc,
    required this.selectedProductIds,
    required this.calculateAveragePrice,
    required this.formatCurrency,
    required this.onProductTap,
    required this.onSortByQuantity,
    required this.onSortByTotal,
    required this.onSortByAvgPrice,
    required this.onToggleProductSelection,
    required this.onSelectAllProducts,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Center(
        child: Text(
          'noDataToDisplay'.tr(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - Sizes.width_48,
          ),
          child: DataTable(
            columnSpacing: 20,
            headingRowColor: WidgetStateColor.resolveWith(
                (states) => Colors.blueGrey.withAlpha(10)),
            headingRowHeight: 50,
            dataRowHeight: 56,
            border: TableBorder.all(color: Colors.grey.shade300),
            columns: [
              DataColumn(
                label: Expanded(
                  child: Text(
                    'product'.tr(),
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              DataColumn(
                label: _buildSortableHeader(
                  context,
                  'quantity'.tr(),
                  sortedBy == 'quantity',
                  isSortedByQuantityAsc,
                  onSortByQuantity,
                ),
              ),
              DataColumn(
                label: _buildSortableHeader(
                  context,
                  'averagePrice'.tr(),
                  sortedBy == 'average',
                  isSortedByAvgPriceAsc,
                  onSortByAvgPrice,
                ),
              ),
              DataColumn(
                label: _buildSortableHeader(
                  context,
                  'total'.tr(),
                  sortedBy == 'total',
                  isSortedByTotalAsc,
                  onSortByTotal,
                ),
              ),
              DataColumn(
                label: Text(
                  'actions'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
            rows: products.asMap().entries.map((entry) {
              final ProductSaleModel product = entry.value;
              final avgPrice = calculateAveragePrice(product);
              final isSelected = selectedProductIds.contains(product.productId);

              return DataRow(
                selected: isSelected,
                color: WidgetStateProperty.resolveWith<Color?>(
                  (Set<WidgetState> states) {
                    if (entry.key.isEven) {
                      return Colors.grey.withAlpha(60);
                    }
                    return null;
                  },
                ),
                cells: [
                  DataCell(
                    SizedBox(
                      width: 0.3 * MediaQuery.of(context).size.width,
                      child: Text(
                        product.name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      product.totalQuantity.toString(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Text(
                      formatCurrency(avgPrice),
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.blue[800]),
                    ),
                  ),
                  DataCell(
                    Text(
                      formatCurrency(product.totalSales),
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.bar_chart, color: Colors.blue),
                          onPressed: () => onProductTap(product),
                          tooltip: 'viewSalesDetails'.tr(),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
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
          mainAxisSize: MainAxisSize.min,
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
