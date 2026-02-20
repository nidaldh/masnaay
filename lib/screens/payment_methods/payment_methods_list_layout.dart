import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';

class PaymentMethodsListLayout extends StatelessWidget {
  final List<PaymentMethodModel> paymentMethods;
  final Function(PaymentMethodModel) onEdit;
  final Function(PaymentMethodModel) onDelete;
  final Function(PaymentMethodModel) onToggleActive;
  final VoidCallback onRefresh;

  const PaymentMethodsListLayout({
    super.key,
    required this.paymentMethods,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleActive,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveUtils.isDesktopOrTabletScreen(context);

    if (paymentMethods.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.payment, size: 64, color: Colors.grey),
            SizedBox(height: Sizes.height_16),
            Text(
              'noPaymentMethods'.tr(),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: Sizes.height_8),
            Text(
              'addPaymentMethodHint'.tr(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    if (isDesktop) {
      return _buildDesktopLayout(context);
    } else {
      return _buildMobileLayout(context);
    }
  }

  Widget _buildDesktopLayout(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: SingleChildScrollView(
        child: DataTable(
          columns: [
            DataColumn(label: Text('paymentMethodName'.tr())),
            DataColumn(label: Text('type'.tr())),
            DataColumn(label: Text('status'.tr())),
            DataColumn(label: Text('requiresReference'.tr())),
            DataColumn(label: Text('actions'.tr())),
          ],
          rows: paymentMethods.map((method) {
            return DataRow(
              cells: [
                DataCell(
                  Row(
                    children: [
                      Icon(
                        _getIconForMethod(method),
                        size: Sizes.iconSize_20,
                        color: theme.colorScheme.primary,
                      ),
                      SizedBox(width: Sizes.width_8),
                      Text(method.name),
                    ],
                  ),
                ),
                DataCell(
                  Chip(
                    label: Text(
                      method.isSystem
                          ? 'systemPaymentMethod'.tr()
                          : 'customPaymentMethod'.tr(),
                      style: TextStyle(fontSize: Sizes.textSize_12),
                    ),
                    backgroundColor: method.isSystem
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                DataCell(
                  Switch(
                    value: method.isActive,
                    onChanged: method.isSystem
                        ? null
                        : (value) => onToggleActive(method),
                  ),
                ),
                DataCell(
                  Icon(
                    method.requiresReference
                        ? Icons.check_circle
                        : Icons.cancel,
                    color:
                        method.requiresReference ? Colors.green : Colors.grey,
                    size: Sizes.iconSize_20,
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!method.isSystem) ...[
                        IconButton(
                          icon: Icon(Icons.edit, size: Sizes.iconSize_20),
                          onPressed: () => onEdit(method),
                          tooltip: 'edit'.tr(),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, size: Sizes.iconSize_20),
                          onPressed: () => onDelete(method),
                          tooltip: 'delete'.tr(),
                          color: theme.colorScheme.error,
                        ),
                      ] else
                        IconButton(
                          icon:
                              Icon(Icons.info_outline, size: Sizes.iconSize_20),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('systemPaymentMethod'.tr()),
                              ),
                            );
                          },
                          tooltip: 'systemPaymentMethod'.tr(),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    final theme = Theme.of(context);

    return ListView.builder(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      itemCount: paymentMethods.length,
      itemBuilder: (context, index) {
        final method = paymentMethods[index];
        return Card(
          margin: EdgeInsets.only(bottom: Sizes.height_12),
          child: ListTile(
            leading: Icon(
              _getIconForMethod(method),
              color: theme.colorScheme.primary,
            ),
            title: Text(method.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: Sizes.height_4),
                Row(
                  children: [
                    Chip(
                      label: Text(
                        method.isSystem
                            ? 'systemPaymentMethod'.tr()
                            : 'customPaymentMethod'.tr(),
                        style: TextStyle(fontSize: Sizes.textSize_10),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    SizedBox(width: Sizes.width_8),
                    if (method.requiresReference)
                      Icon(Icons.receipt,
                          size: Sizes.iconSize_16, color: Colors.blue),
                  ],
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: method.isActive,
                  onChanged: method.isSystem
                      ? null
                      : (value) => onToggleActive(method),
                ),
                if (!method.isSystem) ...[
                  SizedBox(width: Sizes.width_8),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: Sizes.iconSize_20),
                            SizedBox(width: Sizes.width_8),
                            Text('edit'.tr()),
                          ],
                        ),
                        onTap: () =>
                            Future.delayed(Duration.zero, () => onEdit(method)),
                      ),
                      PopupMenuItem(
                        child: Row(
                          children: [
                            Icon(Icons.delete,
                                size: Sizes.iconSize_20,
                                color: theme.colorScheme.error),
                            SizedBox(width: Sizes.width_8),
                            Text('delete'.tr(),
                                style:
                                    TextStyle(color: theme.colorScheme.error)),
                          ],
                        ),
                        onTap: () => Future.delayed(
                            Duration.zero, () => onDelete(method)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getIconForMethod(PaymentMethodModel method) {
    if (method.isCash()) {
      return Icons.money;
    } else if (method.isChecks()) {
      return Icons.check;
    } else {
      return Icons.payment;
    }
  }
}
