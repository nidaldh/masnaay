import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseProductsTable extends StatelessWidget {
  final List<PurchaseProductModel> products;

  const PurchaseProductsTable({
    super.key,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = ResponsiveUtils.isMobileScreen(context);

    if (products.isEmpty) {
      return _buildEmptyState(context, theme);
    }

    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(context, theme),
          SizedBox(height: Sizes.height_12),
          isMobile
              ? _buildMobileProductList(context, theme)
              : _buildDesktopDataTable(context, theme),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme) {
    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      padding: EdgeInsets.all(Sizes.paddingAll_32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        border: Border.all(
          color: theme.dividerColor.withAlpha(100),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: Sizes.iconSize_48,
              color: theme.colorScheme.onSurface.withAlpha(100),
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              'noProducts'.tr(),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(150),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, ThemeData theme) {
    return Row(
      children: [
        Icon(
          Icons.inventory_2,
          size: Sizes.iconSize_20,
          color: theme.primaryColor,
        ),
        SizedBox(width: Sizes.width_8),
        Text(
          'purchaseInvoiceProducts'.tr(),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.paddingAll_8,
            vertical: Sizes.paddingAll_4,
          ),
          decoration: BoxDecoration(
            color: theme.primaryColor.withAlpha(15),
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          child: Text(
            '${products.length} ${products.length == 1 ? 'item' : 'items'}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileProductList(BuildContext context, ThemeData theme) {
    return Column(
      children: products.asMap().entries.map((entry) {
        final index = entry.key;
        final product = entry.value;
        return _buildMobileProductCard(context, theme, product, index);
      }).toList(),
    );
  }

  Widget _buildMobileProductCard(BuildContext context, ThemeData theme,
      PurchaseProductModel product, int index) {
    final total = product.quantity * product.price;

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        border: Border.all(
          color: theme.dividerColor.withAlpha(100),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withAlpha(5),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Header
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withAlpha(15),
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: Sizes.width_12),
                Expanded(
                  child: Text(
                    product.productName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),

            // Product Details Row
            Row(
              children: [
                // Quantity
                Expanded(
                  child: _buildMobileDetailItem(
                    context,
                    theme,
                    icon: Icons.inventory,
                    label: 'quantity'.tr(),
                    value: '${product.quantity}',
                    color: Colors.blue,
                  ),
                ),
                SizedBox(width: Sizes.width_8),

                // Unit Price
                Expanded(
                  child: _buildMobileDetailItem(
                    context,
                    theme,
                    icon: Icons.attach_money,
                    label: 'price'.tr(),
                    value: numberFormatter.format(product.price),
                    color: Colors.green,
                  ),
                ),
                SizedBox(width: Sizes.width_8),

                // Total
                Expanded(
                  child: _buildMobileDetailItem(
                    context,
                    theme,
                    icon: Icons.calculate,
                    label: 'total'.tr(),
                    value: numberFormatter.format(total),
                    color: theme.primaryColor,
                    isHighlighted: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileDetailItem(
    BuildContext context,
    ThemeData theme, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isHighlighted = false,
  }) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      decoration: BoxDecoration(
        color: isHighlighted ? color.withAlpha(15) : color.withAlpha(8),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: isHighlighted
            ? Border.all(color: color.withAlpha(30), width: 1)
            : null,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: Sizes.iconSize_16,
            color: color,
          ),
          SizedBox(height: Sizes.height_4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(150),
              fontSize: Sizes.textSize_10,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_2),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
              color: isHighlighted ? color : theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopDataTable(BuildContext context, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_16),
        border: Border.all(
          color: theme.dividerColor.withAlpha(100),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withAlpha(8),
            blurRadius: Sizes.blurRadius_12,
            offset: Offset(0, Sizes.offset_4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: Sizes.width_32,
            horizontalMargin: Sizes.paddingAll_24,
            headingRowHeight: Sizes.height_64,
            dataRowHeight: Sizes.height_64,
            headingRowColor: WidgetStateColor.resolveWith(
              (states) => theme.primaryColor.withAlpha(15),
            ),
            border: TableBorder(
              horizontalInside: BorderSide(
                color: theme.dividerColor.withAlpha(80),
                width: 1,
              ),
              bottom: BorderSide(
                color: theme.dividerColor.withAlpha(60),
                width: 1,
              ),
            ),
            columns: [
              DataColumn(
                label: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_16,
                    vertical: Sizes.paddingAll_12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(Sizes.paddingAll_8),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                        child: Icon(
                          Icons.tag,
                          size: Sizes.iconSize_18,
                          color: theme.primaryColor,
                        ),
                      ),
                      SizedBox(width: Sizes.width_12),
                      Text(
                        'product'.tr(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                          fontSize: Sizes.textSize_16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DataColumn(
                label: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_16,
                    vertical: Sizes.paddingAll_12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(Sizes.paddingAll_8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withAlpha(20),
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                        child: Icon(
                          Icons.inventory,
                          size: Sizes.iconSize_18,
                          color: Colors.blue,
                        ),
                      ),
                      SizedBox(width: Sizes.width_12),
                      Text(
                        'quantity'.tr(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                          fontSize: Sizes.textSize_16,
                        ),
                      ),
                    ],
                  ),
                ),
                numeric: true,
              ),
              DataColumn(
                label: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_16,
                    vertical: Sizes.paddingAll_12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(Sizes.paddingAll_8),
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(20),
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                        child: Icon(
                          Icons.attach_money,
                          size: Sizes.iconSize_18,
                          color: Colors.green,
                        ),
                      ),
                      SizedBox(width: Sizes.width_12),
                      Text(
                        'price'.tr(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                          fontSize: Sizes.textSize_16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DataColumn(
                label: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_16,
                    vertical: Sizes.paddingAll_12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(Sizes.paddingAll_8),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                        child: Icon(
                          Icons.calculate,
                          size: Sizes.iconSize_18,
                          color: theme.primaryColor,
                        ),
                      ),
                      SizedBox(width: Sizes.width_12),
                      Text(
                        'total'.tr(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                          fontSize: Sizes.textSize_16,
                        ),
                      ),
                    ],
                  ),
                ),
                numeric: true,
              ),
            ],
            rows: products.asMap().entries.map((entry) {
              final index = entry.key;
              final product = entry.value;
              final total = product.quantity * product.price;

              return DataRow(
                color: WidgetStateColor.resolveWith((states) {
                  return index.isEven
                      ? theme.colorScheme.surface
                      : theme.colorScheme.surface.withAlpha(50);
                }),
                cells: [
                  DataCell(
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingAll_12,
                        vertical: Sizes.paddingAll_8,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(Sizes.paddingAll_6),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withAlpha(15),
                              borderRadius:
                                  BorderRadius.circular(Sizes.radius_8),
                            ),
                            child: Text(
                              '${index + 1}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor,
                                fontSize: Sizes.textSize_12,
                              ),
                            ),
                          ),
                          SizedBox(width: Sizes.width_12),
                          Expanded(
                            child: ConstrainedBox(
                              constraints:
                                  BoxConstraints(maxWidth: Sizes.width_200),
                              child: Text(
                                product.productName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingAll_12,
                        vertical: Sizes.paddingAll_8,
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_12,
                          vertical: Sizes.paddingAll_6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withAlpha(20),
                          borderRadius: BorderRadius.circular(Sizes.radius_12),
                          border: Border.all(
                            color: Colors.blue.withAlpha(40),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '${product.quantity}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                            fontSize: Sizes.textSize_16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingAll_12,
                        vertical: Sizes.paddingAll_8,
                      ),
                      child: Text(
                        numberFormatter.format(product.price),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                          fontSize: Sizes.textSize_16,
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingAll_12,
                        vertical: Sizes.paddingAll_8,
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_16,
                          vertical: Sizes.paddingAll_8,
                        ),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withAlpha(15),
                          borderRadius: BorderRadius.circular(Sizes.radius_12),
                          border: Border.all(
                            color: theme.primaryColor.withAlpha(40),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          numberFormatter.format(total),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                            fontSize: Sizes.textSize_16,
                          ),
                        ),
                      ),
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
}
