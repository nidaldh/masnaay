import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/purchase_order_model.dart';
import 'package:mahaly/utils/date_formatter.dart';

class PurchaseReportDataTable extends StatelessWidget {
  final List<PurchasesListItemModel> purchases;
  final Function(num) formatCurrency;
  final Function(PurchasesListItemModel) onPurchaseTap;

  const PurchaseReportDataTable({
    super.key,
    required this.purchases,
    required this.formatCurrency,
    required this.onPurchaseTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Check if any purchase has discount > 0
    final hasDiscounts =
        purchases.any((purchase) => (purchase.discount ?? 0) > 0);

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: DataTable(
        columns: [
          DataColumn(label: Text('contact'.tr())),
          DataColumn(label: Text('date'.tr())),
          DataColumn(label: Text('total'.tr())),
          if (hasDiscounts) DataColumn(label: Text('discount'.tr())),
          DataColumn(label: Text('actions'.tr())),
        ],
        rows: purchases.map((purchase) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  purchase.contactName,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              DataCell(
                Text(
                  dateFormatter.format(purchase.date),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              DataCell(
                Text(
                  formatCurrency(purchase.total),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              if (hasDiscounts)
                DataCell(
                  Text(
                    (purchase.discount ?? 0) > 0
                        ? formatCurrency(purchase.discount!)
                        : '-',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: (purchase.discount ?? 0) > 0
                          ? theme.colorScheme.secondary
                          : theme.colorScheme.onSurface.withAlpha(100),
                    ),
                  ),
                ),
              DataCell(
                IconButton(
                  icon: Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.primary,
                  ),
                  tooltip: 'viewPurchaseInfo'.tr(),
                  onPressed: () => onPurchaseTap(purchase),
                ),
              ),
            ],
            selected: false,
            onSelectChanged: null,
          );
        }).toList(),
      ),
    );
  }
}
