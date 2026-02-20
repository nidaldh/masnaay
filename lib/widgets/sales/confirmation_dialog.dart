import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/controllers/sales_controller.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class ConfirmationDialog extends StatefulWidget {
  final SalesController salesController;
  final CustomerController customerController;

  const ConfirmationDialog({
    super.key,
    required this.salesController,
    required this.customerController,
  });

  @override
  _ConfirmationDialogState createState() => _ConfirmationDialogState();
}

class _ConfirmationDialogState extends State<ConfirmationDialog> {
  bool isFullyPaid = true;
  String? errorMessage;
  final TextEditingController paidAmountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.salesController.paidAmount = widget.salesController.getTotalPrice();
  }

  void updatePaidAmount(String value) {
    final paidAmount = num.tryParse(value) ?? 0;
    if (paidAmount > widget.salesController.getTotalPrice()) {
      errorMessage = 'المبلغ المدفوع يجب أن يكون أقل من أو يساوي المجموع.';
    } else {
      errorMessage = null;
      widget.salesController.setPaidAmount(paidAmount);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = widget.salesController.getTotalPrice();
    final remainingAmount = totalAmount - widget.salesController.paidAmount;

    return AlertDialog(
      title: const Text(
        'تأكيد البيع',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Autocomplete<CustomerModel>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return const Iterable<CustomerModel>.empty();
                }
                return widget.customerController.customers
                    .where((CustomerModel customer) {
                  return customer.name
                      .toLowerCase()
                      .contains(textEditingValue.text.toLowerCase());
                });
              },
              displayStringForOption: (CustomerModel option) => option.name,
              onSelected: (CustomerModel selectedCustomer) {
                widget.salesController.setSelectedCustomer(selectedCustomer);
                setState(() {});
              },
              fieldViewBuilder: (
                BuildContext context,
                TextEditingController fieldTextEditingController,
                FocusNode fieldFocusNode,
                VoidCallback onFieldSubmitted,
              ) {
                return TextField(
                  controller: fieldTextEditingController,
                  focusNode: fieldFocusNode,
                  decoration: InputDecoration(
                    labelText: 'اختر الزبون',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.person_search),
                  ),
                );
              },
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'الطلب مدفوع بالكامل',
                style: TextStyle(fontSize: 14),
              ),
              value: isFullyPaid,
              onChanged: (bool? value) {
                setState(() {
                  isFullyPaid = value ?? false;
                  if (isFullyPaid) {
                    widget.salesController.setPaidAmount(totalAmount);
                    widget.salesController.setSelectedCustomer(null);
                  } else {
                    widget.salesController.setPaidAmount(0);
                  }
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
            ),
            if (!isFullyPaid) ...[
              CustomizedInputField(
                controller: paidAmountController,
                decoration: InputDecoration(
                  labelText: 'المبلغ المدفوع',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  errorText: errorMessage,
                ),
                labelText: 'المبلغ المدفوع',
                isNumber: true,
                onChanged: (value) => updatePaidAmount(value),
              ),
              const SizedBox(height: 10),
              Text(
                'المبلغ المتبقي: ${remainingAmount.toStringAsFixed(1)} ₪',
                style: TextStyle(
                  color: remainingAmount < 0 ? Colors.red : Colors.black,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              if (widget.salesController.selectedCustomer == null)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    'يرجى اختيار زبون للطلب غير المدفوع بالكامل.',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(
            'إلغاء',
            style: TextStyle(color: Colors.red),
          ),
        ),
        ElevatedButton(
          onPressed: (errorMessage != null ||
                  (!isFullyPaid &&
                      widget.salesController.selectedCustomer == null))
              ? null
              : () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('تأكيد'),
        ),
      ],
    );
  }
}
