import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:easy_localization/easy_localization.dart';

class Footer extends StatefulWidget {
  final SalesProvider salesProvider;
  final dynamic orderId;

  const Footer({
    super.key,
    required this.salesProvider,
    this.orderId,
  });

  @override
  State<Footer> createState() => _FooterState();
}

class _FooterState extends State<Footer> {
  late final SalesProvider salesProvider;
  bool initialized = false;

  @override
  void initState() {
    super.initState();
    salesProvider = widget.salesProvider;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Sizes.radius_16)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.25),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, -Sizes.offset_2),
          ),
        ],
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: Sizes.height_3),
            child: CustomizedInputField(
              labelText: 'discount'.tr(),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              controller: salesProvider.discountAmountController,
              icon: Icons.discount,
              onChanged: (_) => setState(() {}),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(Sizes.radius_15),
            ),
            child: Column(
              children: [
                _buildSummaryRow(
                  context,
                  'subtotal'.tr(),
                  salesProvider.getTotalPrice,
                  color: colorScheme.onSurfaceVariant,
                ),
                if (salesProvider.discountAmount > 0)
                  _buildSummaryRow(
                    context,
                    'discount'.tr(),
                    -salesProvider.discountAmount,
                    color: colorScheme.error,
                  ),
                if (salesProvider.netTotalPrice != salesProvider.getTotalPrice)
                  _buildSummaryRow(
                    context,
                    'net_total'.tr(),
                    salesProvider.netTotalPrice,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                if (salesProvider.contactCredit > 0)
                  _buildSummaryRow(
                    context,
                    'used_credit'.tr(),
                    -salesProvider.contactCredit,
                    color: colorScheme.error,
                  ),
                _buildSummaryRow(
                  context,
                  'required_amount'.tr(),
                  salesProvider.requiredAmount,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ],
            ),
          ),

          // Confirm button
          SizedBox(
            width: double.infinity,
            height: Sizes.height_50,
            child: ElevatedButton.icon(
              onPressed: salesProvider.selectedProducts.isEmpty ||
                      salesProvider.isLoading
                  ? null
                  : () async {
                      if (salesProvider.validatePayment(
                          validateProductOnly: true,
                          isEdit: widget.orderId != null)) {
                        if (widget.orderId != null) {
                          await _showConfirmationDialog(context);
                        } else {
                          await _showConfirmationBottomSheet(context);
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_15),
                ),
                backgroundColor: salesProvider.selectedProducts.isEmpty
                    ? colorScheme.surfaceContainerHighest
                    : colorScheme.primaryContainer,
              ),
              icon: Icon(
                widget.orderId != null
                    ? Icons.save
                    : Icons.shopping_cart_checkout,
                color: colorScheme.onPrimaryContainer,
                size: Sizes.iconSize_20,
              ),
              label: salesProvider.isLoading
                  ? SizedBox(
                      height: Sizes.height_25,
                      width: Sizes.width_20,
                      child: CircularProgressIndicator(
                          strokeWidth: Sizes.size_5,
                          color: colorScheme.onPrimaryContainer),
                    )
                  : Text(
                      widget.orderId != null
                          ? 'confirm_edits'.tr()
                          : 'confirm_sale'.tr(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    num value, {
    Color? color,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    final formattedValue = numberFormatter.format(value.abs());
    final prefix = (value < 0) ? '-' : '';
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: fontWeight,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            '$prefix$formattedValue',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: fontWeight,
              color: color ?? Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showConfirmationDialog(BuildContext context) async {
    final colorScheme = Theme.of(context).colorScheme;

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('confirm_edits'.tr(),
              style: Theme.of(context).textTheme.titleLarge),
          content: Text('confirm_save_edits'.tr(),
              style: Theme.of(context).textTheme.bodyLarge),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_16)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'cancel'.tr(),
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: colorScheme.error),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await salesProvider.editOrder(context, widget.orderId);
                context.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primaryContainer,
                foregroundColor: colorScheme.onPrimaryContainer,
              ),
              child: Text('confirm'.tr(),
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: colorScheme.onPrimaryContainer)),
            ),
          ],
        );
      },
    );
  }

  Future<bool> _showConfirmationBottomSheet(BuildContext context) async {
    return await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(Sizes.radius_24)),
          ),
          builder: (BuildContext context) {
            return ConfirmBottomSheet(
              totalAmount: salesProvider.netTotalPrice,
              provider: salesProvider,
              onConfirm: () async {
                // await salesProvider.addPayment();
              },
            );
          },
        ) ??
        false;
  }
}
