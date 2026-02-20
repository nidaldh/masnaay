import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class ReviewStep extends StatelessWidget {
  final SalesProvider provider;
  final dynamic orderId;

  const ReviewStep({
    super.key,
    required this.provider,
    this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Sizes.height_12,
        children: [
          _card(context, 'orderSummary'.tr(), [
            _buildTypeRow(context),
            SizedBox(height: Sizes.height_8),
            _buildCustomerRow(context),
          ]),
          _card(context, 'products'.tr(), [
            _buildItemsOrManual(context),
          ]),
          _card(context, 'orderSummary'.tr(), [
            _buildTotals(context),
          ]),
        ],
      ),
    );
  }

  Widget _buildTypeRow(BuildContext context) {
    final label =
        provider.hasProducts ? 'products'.tr() : 'manualEntryMode'.tr();
    return Row(
      children: [
        Icon(Icons.info_outline, size: 18),
        SizedBox(width: Sizes.width_8),
        Text(label),
      ],
    );
  }

  Widget _buildCustomerRow(BuildContext context) {
    final contact = provider.selectedContact;
    return Row(
      children: [
        Icon(Icons.person_outline, size: 18),
        SizedBox(width: Sizes.width_8),
        Expanded(
          child: Text(
            contact?.name ?? 'customerData'.tr(),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildItemsOrManual(BuildContext context) {
    if (!provider.hasProducts) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('total'.tr()),
          Text(numberFormatter.format(provider.getTotalPrice)),
        ],
      );
    }

    final entries = provider.selectedProducts.entries.toList();
    return Column(
      children: [
        for (final entry in entries)
          _itemRow(
              context, entry.key, entry.value, provider.customPrices[entry.key])
      ],
    );
  }

  Widget _itemRow(
      BuildContext context, ProductModel product, num qty, num? price) {
    final unitPrice = price ?? product.salePrice;
    final total = unitPrice * qty;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_6),
      child: Row(
        children: [
          Expanded(
              child: Text(product.name,
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
          Text('x$qty'),
          SizedBox(width: Sizes.width_8),
          Text(numberFormatter.format(total)),
        ],
      ),
    );
  }

  Widget _buildTotals(BuildContext context) {
    final rows = <Widget>[];
    rows.add(_kv(context, 'subtotal'.tr(), provider.getTotalPrice));
    if (provider.discountAmount > 0) {
      rows.add(_kv(context, 'discount'.tr(), -provider.discountAmount));
    }
    if (provider.netTotalPrice != provider.getTotalPrice) {
      rows.add(_kv(context, 'netTotal'.tr(), provider.netTotalPrice));
    }
    if (provider.contactCredit > 0) {
      rows.add(_kv(context, 'usedCredit'.tr(), -provider.contactCredit));
      rows.add(_kv(context, 'requiredAmount'.tr(), provider.requiredAmount));
    }

    return Container(
      margin: EdgeInsets.only(top: Sizes.height_8),
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Column(children: rows),
    );
  }

  Widget _kv(BuildContext context, String k, num v) {
    final formatted = numberFormatter.format(v.abs());
    final prefix = v < 0 ? '-' : '';
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k),
          Text('$prefix$formatted'),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: Sizes.height_8),
            ...children,
          ],
        ),
      ),
    );
  }
}
