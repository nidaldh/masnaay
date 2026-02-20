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
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Sizes.paddingAll_8,
        children: [
          if (salesProvider.showDiscountField)
            CustomizedInputField(
              labelText: 'الخصم الإجمالي',
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              controller: salesProvider.discountAmountController,
              onChanged: (_) {
                setState(() {});
              },
            ),
          Text(
            'المحموع الفرعي: ${numberFormatter.format(salesProvider.getTotalPrice)}',
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Text(
            'الخصم: ${numberFormatter.format(salesProvider.discountAmount)}',
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Text(
            'المحموع النهائي: ${numberFormatter.format(salesProvider.netTotalPrice)}',
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Center(child: _buildConfirmButton(salesProvider, context: context)),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(SalesProvider salesProvider,
      {required BuildContext context}) {
    return ElevatedButton(
      onPressed:
          salesProvider.selectedProducts.isEmpty || salesProvider.isLoading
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
          borderRadius: BorderRadius.circular(8),
        ),
        backgroundColor: salesProvider.selectedProducts.isEmpty
            ? Colors.grey
            : Colors.green[400],
      ),
      child: salesProvider.isLoading
          ? const CircularProgressIndicator()
          : Text(
              widget.orderId != null ? 'تأكيد التعديلات' : 'تأكيد البيع',
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
    );
  }

  Future<void> _showConfirmationDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد التعديلات'),
          content: const Text('هل أنت متأكد من حفظ التعديلات؟'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'إلغاء',
                style: TextStyle(color: Colors.red),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await salesProvider.editOrder(widget.orderId);
                context.pop();
              },
              child: const Text('تأكيد'),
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
            borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
          ),
          builder: (BuildContext context) {
            return ConfirmBottomSheet();
          },
        ) ??
        false;
  }
}
