import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class DesktopReturnListLayout extends StatelessWidget {
  final List<ReturnModel> returns;
  const DesktopReturnListLayout({super.key, required this.returns});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customerReturns = returns
        .where((element) => element.returnType == ReturnType.customer)
        .toList();
    final vendorReturns = returns
        .where((element) => element.returnType == ReturnType.vendor)
        .toList();

    final totalCustomerReturns = customerReturns.fold<double>(
        0, (sum, item) => sum + item.netTotal.toDouble());
    final totalVendorReturns = vendorReturns.fold<double>(
        0, (sum, item) => sum + item.netTotal.toDouble());

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTotals(theme, totalCustomerReturns, totalVendorReturns),
          SizedBox(height: Sizes.height_20),
          SizedBox(
            width: double.infinity,
            child: DataTable(
              columns: [
                DataColumn(label: Text('returnTypeLabel'.tr())),
                DataColumn(label: Text('contactLabel'.tr())),
                DataColumn(label: Text('dateLabel'.tr())),
                DataColumn(label: Text('totalLabel'.tr())),
                DataColumn(label: Text('')),
              ],
              rows: returns.map((returnModel) {
                return DataRow(
                  cells: [
                    DataCell(Text(returnModel.returnTypeDisplay)),
                    DataCell(
                        Text(returnModel.contactName ?? 'notAvailable'.tr())),
                    DataCell(Text(dateFormatter.format(returnModel.date))),
                    DataCell(
                        Text(numberFormatter.format(returnModel.netTotal))),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios),
                        onPressed: () {
                          if (returnModel.id != null) {
                            navigateTo('/return/${returnModel.id}');
                          }
                        },
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotals(
      ThemeData theme, double totalCustomer, double totalVendor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _totalCard(
          theme,
          'totalCustomerReturns'.tr(),
          totalCustomer,
          Colors.blue,
        ),
        _totalCard(
          theme,
          'totalVendorReturns'.tr(),
          totalVendor,
          Colors.green,
        ),
      ],
    );
  }

  Widget _totalCard(ThemeData theme, String title, double total, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_8),
            Text(
              numberFormatter.format(total),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
