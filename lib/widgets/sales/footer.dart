import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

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
          // Discount input field
          if (salesProvider.showDiscountField)
            Padding(
              padding: EdgeInsets.only(bottom: Sizes.height_16),
              child: CustomizedInputField(
                labelText: 'الخصم',
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                controller: salesProvider.discountAmountController,
                icon: Icons.discount,
                onChanged: (_) => setState(() {}),
              ),
            ),

          // Order summary section
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(Sizes.radius_15),
            ),
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            margin: EdgeInsets.only(bottom: Sizes.height_16),
            child: Column(
              children: [
                _buildSummaryRow(
                  context,
                  'المجموع الفرعي',
                  salesProvider.getTotalPrice,
                  color: colorScheme.onSurfaceVariant,
                ),
                if (salesProvider.discountAmount > 0)
                  _buildSummaryRow(
                    context,
                    'الخصم',
                    -salesProvider.discountAmount,
                    color: colorScheme.error,
                  ),
                if (salesProvider.netTotalPrice != salesProvider.getTotalPrice)
                  _buildSummaryRow(
                    context,
                    'المجموع النهائي',
                    salesProvider.netTotalPrice,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                if (salesProvider.usedCustomerCredit > 0)
                  _buildSummaryRow(
                    context,
                    'الرصيد المستخدم',
                    -salesProvider.usedCustomerCredit,
                    color: colorScheme.error,
                  ),
                _buildSummaryRow(
                  context,
                  'المبلغ المطلوب',
                  salesProvider.requiredAmount,
                  color: colorScheme.primary,
                  fontSize: Sizes.textSize_16,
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
                      if (salesProvider.validateSale(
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
                          ? 'تأكيد التعديلات'
                          : 'تأكيد البيع',
                      style: TextStyle(
                        fontSize: Sizes.textSize_16,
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
    double? fontSize,
  }) {
    final formattedValue = numberFormatter.format(value.abs());
    final prefix = (value < 0) ? '-' : '';
    final textSize = fontSize ?? Sizes.textSize_14;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: textSize,
              fontWeight: fontWeight,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            '$prefix$formattedValue',
            style: TextStyle(
              fontSize: textSize,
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
          title: Text('تأكيد التعديلات'),
          content: Text('هل أنت متأكد من حفظ التعديلات؟'),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_16)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'إلغاء',
                style: TextStyle(color: colorScheme.error),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await salesProvider.editOrder(widget.orderId);
                context.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primaryContainer,
                foregroundColor: colorScheme.onPrimaryContainer,
              ),
              child: Text('تأكيد'),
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
            return ConfirmBottomSheet();
          },
        ) ??
        false;
  }
}
