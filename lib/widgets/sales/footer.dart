import 'package:flutter/material.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class Footer extends StatefulWidget {
  const Footer({super.key});

  @override
  State<Footer> createState() => _FooterState();
}

class _FooterState extends State<Footer> {
  @override
  Widget build(BuildContext context) {
    final salesProvider = Provider.of<SalesProvider>(context);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          if (salesProvider.showDiscountField)
            CustomizedInputField(
              labelText: 'الخصم الإجمالي',
              isNumber: true,
              controller: salesProvider.discountAmountController,
              onChanged: (_) {
                setState(() {});
              },
            ),
          SizedBox(height: salesProvider.showDiscountField ? 16 : 0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildConfirmButton(salesProvider, context: context),
              Text(
                'المجموع: ${salesProvider.netTotalPrice.toStringAsFixed(1)} ₪',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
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
                  )) {
                    await _showConfirmationDialog(context);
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
          : const Text(
              'تأكيد البيع',
              style: TextStyle(fontSize: 12, color: Colors.white),
            ),
    );
  }

  Future<bool> _showConfirmationDialog(BuildContext context) async {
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
